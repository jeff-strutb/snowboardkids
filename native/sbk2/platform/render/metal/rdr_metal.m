/* rdr_metal.m: the renderer interface (render/rdr.h) on Metal (macOS, iOS).
 *
 * Frames are drawn offscreen, 4 samples to a pixel, with a depth buffer, at the
 * window's resolution and shape, so that geometry and texture filtering are worked out
 * for each output pixel and nothing is stretched. The colour combiner, the tiles' wrap, mirror and mask rules and the
 * alpha compare run in the fragment shader from each draw's state; the blender's
 * modes are fixed-function blends. A finished frame is put into the window's Metal
 * layer (the host's), pixel on pixel. Without a window it is
 * drawn all the same, for screenshots.
 *
 * Consecutive draws under the same state are one draw (rdr_batch.h), their
 * vertices written straight into the frame's buffer, one of three frames' in
 * flight: the CPU never waits for the GPU unless it is three frames ahead.
 *
 * On iOS a frame is one pass from start to end, its depth cleared by a draw where the Mac
 * begins another pass. The samples and their depth then never leave the GPU's own tile
 * memory and have none elsewhere, which at a phone's resolution would be 100 MB and more. */
#import <Metal/Metal.h>
#import <QuartzCore/CAMetalLayer.h>
#include <TargetConditionals.h>
#include <simd/simd.h>
#include <math.h>
#include <stdlib.h>
#include <string.h>
#include "../rdr_batch.h"
#include "host.h"

extern volatile int sbk_frames_shown;   /* os/thread.c (SBK_STATS) */

static const char *k_shader =
"#include <metal_stdlib>\n"
"using namespace metal;\n"
"struct VIn { float4 pos [[attribute(0)]]; float2 st [[attribute(1)]]; float4 rgba [[attribute(2)]]; };\n"
"struct VOut { float4 pos [[position]]; float2 st; float4 rgba [[center_no_perspective]]; float w; };\n"
"struct Tile { float4 org; int4 size; int4 wrap; int4 cl; };\n"
"struct U { int4 cc[4]; float4 prim, env, fog, blendc; float plod, scale; int cycle, filter, fog_blend;\n"
"           int alpha_cmp, ntex, balpha, lodn, seed, pad0; float2 fb; Tile tile[10]; float2 fade; };\n"
"float noise8(float2 p, int seed) {   /* the console's random value for each pixel, 0..1, new each frame */\n"
"  uint h = uint(p.x) * 1973u + uint(p.y) * 9277u + uint(seed) * 26699u; h = (h ^ (h >> 13)) * 1274126177u;\n"
"  return float((h ^ (h >> 16)) & 255u) / 255.0; }\n"
"vertex VOut vs(VIn v [[stage_in]], constant U &u [[buffer(1)]]) {\n"
"  VOut o; float w = v.pos.w;\n"
"  o.pos = float4(v.pos.x / u.fb.x * 2.0 - w, w - v.pos.y / u.fb.y * 2.0, (v.pos.z + w) * 0.5, w);\n"
"  o.st = v.st; o.rgba = v.rgba; o.w = w; return o; }\n"
"int wrapi(int i, int n, int clampv, int mirror, int mask, int cw) {\n"
"  if (clampv != 0 && cw > 0) i = clamp(i, 0, cw - 1);\n"
"  if (mask > 0) { int m = ((i % mask) + mask) % mask;\n"
"    if (mirror != 0 && (((i < 0 ? -i - 1 : i) / mask) & 1) != 0) m = mask - 1 - m;\n"
"    return min(m, n - 1); }\n"
"  return clamp(i, 0, n - 1); }\n"
"float4 texel(texture2d<float> t, constant Tile &tl, float2 st, int filter) {\n"
"  float x = st.x * tl.org.z - tl.org.x, y = st.y * tl.org.w - tl.org.y;\n"
"  int w = tl.size.x, h = tl.size.y;\n"
"  if (filter == 0) {\n"
"    int ix = wrapi(int(floor(x)), w, tl.wrap.x, tl.wrap.z, tl.size.z, tl.cl.x);\n"
"    int iy = wrapi(int(floor(y)), h, tl.wrap.y, tl.wrap.w, tl.size.w, tl.cl.y);\n"
"    return t.read(uint2(ix, iy)); }\n"
"  float fx = x - floor(x), fy = y - floor(y); int x0 = int(floor(x)), y0 = int(floor(y));\n"
"  int xa = wrapi(x0, w, tl.wrap.x, tl.wrap.z, tl.size.z, tl.cl.x), xb = wrapi(x0 + 1, w, tl.wrap.x, tl.wrap.z, tl.size.z, tl.cl.x);\n"
"  int ya = wrapi(y0, h, tl.wrap.y, tl.wrap.w, tl.size.w, tl.cl.y), yb = wrapi(y0 + 1, h, tl.wrap.y, tl.wrap.w, tl.size.w, tl.cl.y);\n"
"  float4 p00 = t.read(uint2(xa, ya)), p10 = t.read(uint2(xb, ya)), p01 = t.read(uint2(xa, yb)), p11 = t.read(uint2(xb, yb));\n"
"  if (filter == 2) return mix(mix(p00, p10, fx), mix(p01, p11, fx), fy);\n"
"  return fx + fy < 1.0 ? p00 + fx * (p10 - p00) + fy * (p01 - p00)\n"
"                       : p11 + (1.0 - fx) * (p01 - p11) + (1.0 - fy) * (p10 - p11); }\n"
"float4 inp(int c, float4 comb, float4 t0, float4 t1, float4 sh, constant U &u, float lfrac) {\n"
"  switch (c) {\n"
"  case 0: return comb; case 1: return t0; case 2: return t1; case 3: return u.prim; case 4: return sh;\n"
"  case 5: return u.env; case 6: return float4(1.0); case 8: return float4(0.5);\n"
"  case 11: return float4(comb.a); case 12: return float4(t0.a); case 13: return float4(t1.a);\n"
"  case 14: return float4(u.prim.a); case 15: return float4(sh.a); case 16: return float4(u.env.a);\n"
"  case 17: return float4(lfrac);\n"
"  case 18: return float4(u.plod);\n"
"  default: return float4(0.0); } }\n"
"fragment float4 fs(VOut i [[stage_in]], constant U &u [[buffer(1)]],\n"
"                   texture2d<float> t0t [[texture(0)]], texture2d<float> t1t [[texture(1)]],\n"
"                   array<texture2d<float>, 8> lt [[texture(2)]]) {\n"
"  float4 t0 = float4(0.0), t1 = float4(0.0), comb = float4(0.0); float lfrac = 0.0;\n"
"  float4 sh = saturate(i.rgba);   /* (a pixel an edge cuts has its middle outside) */\n"
"  if (u.lodn > 0) {\n"
"    float2 dx = dfdx(i.st), dy = dfdy(i.st);\n"
"    float lod = max(max(abs(dx.x), abs(dx.y)), max(abs(dy.x), abs(dy.y))) * u.scale;\n"
"    int level = 0;\n"
"    if (lod >= 1.0) { level = min(int(floor(log2(lod))), 7); lfrac = min(lod / exp2(float(level)) - 1.0, 1.0); }\n"
"    int a = min(level, u.lodn - 1), b = min(level + 1, u.lodn - 1);\n"
"    if (level >= u.lodn - 1) lfrac = 1.0;\n"
"    t0 = texel(lt[a], u.tile[2 + a], i.st, u.filter);\n"
"    t1 = texel(lt[b], u.tile[2 + b], i.st, u.filter);\n"
"  } else {\n"
"  if ((u.ntex & 1) != 0) t0 = texel(t0t, u.tile[0], i.st, u.filter);\n"
"  if ((u.ntex & 2) != 0) t1 = texel(t1t, u.tile[1], i.st, u.filter);\n"
"  }\n"
"  for (int c = 0; c < u.cycle; c++) {\n"
"    int4 r = u.cc[c * 2], a = u.cc[c * 2 + 1];\n"
"    float3 rgb = (inp(r.x, comb, t0, t1, sh, u, lfrac).rgb - inp(r.y, comb, t0, t1, sh, u, lfrac).rgb) *\n"
"                 inp(r.z, comb, t0, t1, sh, u, lfrac).rgb + inp(r.w, comb, t0, t1, sh, u, lfrac).rgb;\n"
"    float al = (inp(a.x, comb, t0, t1, sh, u, lfrac).a - inp(a.y, comb, t0, t1, sh, u, lfrac).a) *\n"
"               inp(a.z, comb, t0, t1, sh, u, lfrac).a + inp(a.w, comb, t0, t1, sh, u, lfrac).a;\n"
"    comb = clamp(float4(rgb, al), 0.0, 1.0); }\n"
"  float edge = fwidth(comb.a);\n"
"  if (u.alpha_cmp == 1 && comb.a < u.blendc.a) discard_fragment();\n"
"  if (u.alpha_cmp == 2 && comb.a < noise8(floor(i.pos.xy / u.scale), u.seed)) discard_fragment();\n"
"  if (u.alpha_cmp == 3 && comb.a < 0.5) discard_fragment();\n"
"  if (u.alpha_cmp == 5) comb.a = saturate((comb.a - 0.125) / max(edge, 0.004) + 0.5);\n"
"  if (u.alpha_cmp >= 4 && comb.a < 1.0 / 255.0) discard_fragment();\n"
"  if (u.fog_blend != 0) comb.rgb = mix(comb.rgb, u.fog.rgb, sh.a);\n"
"  if (u.balpha == 1) comb.a = u.fog.a; else if (u.balpha == 2) comb.a = sh.a; else if (u.balpha == 3) comb.a = 1.0;\n"
"  if (u.fade.y > u.fade.x) comb.a *= saturate((u.fade.y - i.w) / (u.fade.y - u.fade.x));   /* the far distance */\n"
"  return comb; }\n"
"struct BOut { float4 pos [[position]]; float2 uv; };\n"
"vertex BOut bvs(uint vid [[vertex_id]], constant float4 &r [[buffer(0)]]) {\n"
"  float2 p = float2((vid & 1) ? 1.0 : 0.0, (vid & 2) ? 1.0 : 0.0);\n"
"  BOut o; o.pos = float4(r.x + p.x * r.z, -(r.y + p.y * r.w), 0.0, 1.0); o.uv = p; return o; }\n"
"fragment float4 bfs(BOut i [[stage_in]], texture2d<float> t [[texture(0)]]) {\n"
"  constexpr sampler s(filter::linear); return t.sample(s, i.uv); }\n";

#if TARGET_OS_IPHONE
/* the whole picture at the farthest depth */
static const char *k_shader_far =
"#include <metal_stdlib>\n"
"using namespace metal;\n"
"vertex float4 far_vs(uint vid [[vertex_id]]) {\n"
"  return float4((vid & 1) ? 3.0 : -1.0, (vid & 2) ? 3.0 : -1.0, 1.0, 1.0); }\n";
static id<MTLRenderPipelineState> s_far;
#if TARGET_OS_SIMULATOR
#define TILE_MEMORY MTLStorageModePrivate             /* (it has no other) */
#else
#define TILE_MEMORY MTLStorageModeMemoryless
#endif
#else
#define TILE_MEMORY MTLStorageModePrivate
#endif

typedef struct { simd_float4 org; simd_int4 size; simd_int4 wrap; simd_int4 cl; } TileU;
typedef struct {
    simd_int4 cc[4];
    simd_float4 prim, env, fog, blendc;
    float plod, scale;                                /* scale: target pixels to one of the picture's */
    int cycle, filter, fog_blend;
    int alpha_cmp, ntex, balpha, lodn, seed, pad0;
    simd_float2 fb;
    TileU tile[10];
    simd_float2 fade;                                 /* the far distance: from, to */
} Uniforms;

static id<MTLDevice> s_dev;
static id<MTLCommandQueue> s_q;
#define SAMPLES 4                                     /* multisampling: the console's edge coverage */
static id<MTLRenderPipelineState> s_pipe[5], s_blit;   /* opaque, alpha, add, keep; alpha to coverage */
static id<MTLRenderPipelineState> s_blit_ms;           /* the blit into the frame's own samples (rdr_blur) */
static id<MTLTexture> s_small[RDR_BLUR_MOST];          /* the blur's pictures, made when there is one */
static int s_nsmall;
static id<MTLDepthStencilState> s_ds[2][2][2];       /* [test][write][decal] */
static id<MTLTexture> s_color, s_depth, s_dummy, s_ms;   /* s_ms: the multisampled colour, resolved into s_color */
static id<MTLCommandBuffer> s_cb;
static id<MTLRenderCommandEncoder> s_enc;
#define NF 3                                          /* frames in flight */
static id<MTLBuffer> s_vb[NF];                        /* each frame's vertices */
static size_t s_vused;
static int s_slot;
static dispatch_semaphore_t s_inflight;
static float s_fb_w, s_fb_h;                          /* the picture's size, in its own pixels */
static int s_tw, s_th;                                /* the target: the frame at the output's size */
static float s_scale = 1, s_sx = 1, s_sy = 1;         /* target pixels to one of the picture's: s_sx
                                                         across, s_sy (and s_scale) down */
static NSMutableArray *s_tex;                         /* handle -> texture (NSNull: free) */
static uint32_t *s_pixels;
static int s_px_w, s_px_h;

static CAMetalLayer *s_layer;                         /* the window's; nil: none */
static id<CAMetalDrawable> s_next;                    /* what the next picture is shown on */

/* the draw being gathered: what it will bind, and its vertices' run in the
 * frame's buffer (count 0: none) */
static struct {
    int mode, sc[4], tex[RDR_NTEX];
    Uniforms u;
    NSUInteger first, count;
    RdrState st;                                      /* the state of the last draw added, */
    int depth;                                        /* and whether it tested depth */
} s_b;
/* what the frame's encoder has bound (mode -1 and so on: nothing yet) */
static struct {
    int mode, sc[4], tex[RDR_NTEX], vb;
    Uniforms u;
    int has_u;
} s_bound;

int rdr_presents(void) { return 1; }

/* the window's Metal layer, taken on the main thread when the window opens */
void rdr_window(void)
{
    s_layer = (__bridge CAMetalLayer *)host_window_handle();
}

#if TARGET_OS_IPHONE
/* the GPU has finished all it was given (the host asks this before the program goes into the
 * background, where it must not use it; no picture is being drawn) */
void rdr_metal_rests(void)
{
    int k;
    s_next = nil;
    if (!s_inflight)
        return;
    for (k = 0; k < NF; k++)
        dispatch_semaphore_wait(s_inflight, DISPATCH_TIME_FOREVER);
    for (k = 0; k < NF; k++)
        dispatch_semaphore_signal(s_inflight);
}

void rdr_window_gone(void)
{
    rdr_metal_rests();
    s_layer = nil;
    s_color = s_ms = s_depth = nil;
}
#endif

int rdr_init(void)
{
    @autoreleasepool {
        NSError *err = nil;
        id<MTLLibrary> lib;
        MTLRenderPipelineDescriptor *d;
        MTLVertexDescriptor *vd;
        int b, t, w, k;
        s_dev = MTLCreateSystemDefaultDevice();
        if (!s_dev)
            return 0;
        s_q = [s_dev newCommandQueue];
        lib = [s_dev newLibraryWithSource:[NSString stringWithUTF8String:k_shader] options:nil error:&err];
        if (!lib) {
            NSLog(@"rdr_metal: %@", err);
            return 0;
        }
        vd = [MTLVertexDescriptor vertexDescriptor];
        vd.attributes[0].format = MTLVertexFormatFloat4;
        vd.attributes[0].offset = offsetof(RdrVtx, x);
        vd.attributes[1].format = MTLVertexFormatFloat2;
        vd.attributes[1].offset = offsetof(RdrVtx, s);
        vd.attributes[2].format = MTLVertexFormatFloat4;
        vd.attributes[2].offset = offsetof(RdrVtx, r);
        vd.layouts[0].stride = sizeof(RdrVtx);
        for (b = 0; b < 5; b++) {                     /* opaque, alpha, add, keep; texture edges */
            d = [MTLRenderPipelineDescriptor new];
            d.vertexFunction = [lib newFunctionWithName:@"vs"];
            d.fragmentFunction = [lib newFunctionWithName:@"fs"];
            d.vertexDescriptor = vd;
            d.colorAttachments[0].pixelFormat = MTLPixelFormatBGRA8Unorm;
            d.depthAttachmentPixelFormat = MTLPixelFormatDepth32Float;
            d.rasterSampleCount = SAMPLES;
            if (b == 4)                               /* coverage times alpha: an alpha-cut edge, */
                d.alphaToCoverageEnabled = YES;       /* anti-aliased, in any draw order */
            if (b == RDR_BLEND_ALPHA || b == RDR_BLEND_ADD) {
                d.colorAttachments[0].blendingEnabled = YES;
                d.colorAttachments[0].sourceRGBBlendFactor = MTLBlendFactorSourceAlpha;
                d.colorAttachments[0].destinationRGBBlendFactor =
                    b == RDR_BLEND_ADD ? MTLBlendFactorOne : MTLBlendFactorOneMinusSourceAlpha;
                d.colorAttachments[0].sourceAlphaBlendFactor = MTLBlendFactorZero;
                d.colorAttachments[0].destinationAlphaBlendFactor = MTLBlendFactorOne;
            }
            if (b == RDR_BLEND_MEM)
                d.colorAttachments[0].writeMask = MTLColorWriteMaskNone;
            s_pipe[b] = [s_dev newRenderPipelineStateWithDescriptor:d error:&err];
            if (!s_pipe[b]) {
                NSLog(@"rdr_metal: %@", err);
                return 0;
            }
        }
        d = [MTLRenderPipelineDescriptor new];
        d.vertexFunction = [lib newFunctionWithName:@"bvs"];
        d.fragmentFunction = [lib newFunctionWithName:@"bfs"];
        d.colorAttachments[0].pixelFormat = MTLPixelFormatBGRA8Unorm;
        s_blit = [s_dev newRenderPipelineStateWithDescriptor:d error:&err];
        d.depthAttachmentPixelFormat = MTLPixelFormatDepth32Float;
        d.rasterSampleCount = SAMPLES;
        s_blit_ms = [s_dev newRenderPipelineStateWithDescriptor:d error:&err];
        if (!s_blit || !s_blit_ms) {
            NSLog(@"rdr_metal: %@", err);
            return 0;
        }
#if TARGET_OS_IPHONE
        lib = [s_dev newLibraryWithSource:[NSString stringWithUTF8String:k_shader_far] options:nil error:&err];
        d = [MTLRenderPipelineDescriptor new];
        d.vertexFunction = [lib newFunctionWithName:@"far_vs"];
        d.colorAttachments[0].pixelFormat = MTLPixelFormatBGRA8Unorm;
        d.colorAttachments[0].writeMask = MTLColorWriteMaskNone;
        d.depthAttachmentPixelFormat = MTLPixelFormatDepth32Float;
        d.rasterSampleCount = SAMPLES;
        s_far = lib ? [s_dev newRenderPipelineStateWithDescriptor:d error:&err] : nil;
        if (!s_far) {
            NSLog(@"rdr_metal: %@", err);
            return 0;
        }
#endif
        for (t = 0; t < 2; t++)
            for (w = 0; w < 2; w++)
                for (k = 0; k < 2; k++) {
                    MTLDepthStencilDescriptor *dd = [MTLDepthStencilDescriptor new];
                    dd.depthCompareFunction = t ? (k ? MTLCompareFunctionLessEqual : MTLCompareFunctionLess)
                                                : MTLCompareFunctionAlways;
                    dd.depthWriteEnabled = w ? YES : NO;
                    s_ds[t][w][k] = [s_dev newDepthStencilStateWithDescriptor:dd];
                }
        {
            MTLTextureDescriptor *td =
                [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatRGBA8Unorm width:1 height:1
                                                               mipmapped:NO];
            uint32_t z = 0;
            s_dummy = [s_dev newTextureWithDescriptor:td];
            [s_dummy replaceRegion:MTLRegionMake2D(0, 0, 1, 1) mipmapLevel:0 withBytes:&z bytesPerRow:4];
        }
        s_tex = [NSMutableArray arrayWithObject:[NSNull null]];   /* handle 0: none */
        for (k = 0; k < NF; k++)
            s_vb[k] = [s_dev newBufferWithLength:1u << 20 options:MTLResourceStorageModeShared];
        s_inflight = dispatch_semaphore_create(NF);
        return 1;
    }
}

static void begin_pass(MTLLoadAction color, MTLLoadAction depth)
{
    MTLRenderPassDescriptor *p = [MTLRenderPassDescriptor renderPassDescriptor];
    p.colorAttachments[0].texture = s_ms;
    p.colorAttachments[0].resolveTexture = s_color;
    p.colorAttachments[0].loadAction = color;
    p.colorAttachments[0].clearColor = MTLClearColorMake(0, 0, 0, 1);
    p.colorAttachments[0].storeAction = MTLStoreActionUnknown;   /* (end_pass says) */
    p.depthAttachment.texture = s_depth;
    p.depthAttachment.loadAction = depth;
    p.depthAttachment.clearDepth = 1.0;
    p.depthAttachment.storeAction = MTLStoreActionDontCare;   /* (each pass clears its own) */
    s_enc = [s_cb renderCommandEncoderWithDescriptor:p];
#if TARGET_OS_IPHONE
    if ([s_dev supportsFamily:MTLGPUFamilyApple4])    /* (the simulator and the oldest iPads have none) */
#endif
    [s_enc setDepthClipMode:MTLDepthClipModeClamp];   /* the drawer has clipped already */
    [s_enc setViewport:(MTLViewport){ 0, 0, s_tw, s_th, 0, 1 }];
    s_bound.mode = -1;                                /* a new encoder: nothing bound */
    s_bound.sc[0] = -1;
    s_bound.has_u = s_bound.vb = 0;
    memset(s_bound.tex, -1, sizeof s_bound.tex);
}

/* the pass ended: the samples kept for another of this frame, or resolved into the frame */
static void end_pass(int last)
{
    [s_enc setColorStoreAction:last ? MTLStoreActionMultisampleResolve : MTLStoreActionStore atIndex:0];
    [s_enc endEncoding];
    s_enc = nil;
}

static uint32_t s_frames;                              /* the noise's seed */

static void flush(void);

/* The layer has a drawable again once the display has shown one: that is the wait. */
int rdr_wait(int *w, int *h)
{
    *w = *h = 0;
    if (!s_layer)
        return 0;
    @autoreleasepool {
        host_window_pixels(w, h);                     /* (the layer is set to the window's size) */
        if (*w <= 0 || *h <= 0)
            return 0;
        if ([s_layer device] != s_dev)
            [s_layer setDevice:s_dev];
        s_next = nil;
        s_next = [s_layer nextDrawable];
        if (!s_next)
            return 0;
        *w = (int)s_next.texture.width;
        *h = (int)s_next.texture.height;
    }
    return 1;
}

void rdr_frame_begin(float fb_w, float fb_h, int tw, int th)
{
    s_frames++;
    @autoreleasepool {
        if (!s_color || tw != s_tw || th != s_th) {
            MTLTextureDescriptor *td =
                [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatBGRA8Unorm width:tw
                                                                  height:th mipmapped:NO];
            td.usage = MTLTextureUsageRenderTarget | MTLTextureUsageShaderRead;
            td.storageMode = MTLStorageModePrivate;
            s_color = [s_dev newTextureWithDescriptor:td];
            td.textureType = MTLTextureType2DMultisample;
            td.sampleCount = SAMPLES;
            td.usage = MTLTextureUsageRenderTarget;
#if TARGET_OS_IPHONE
            td.storageMode = TILE_MEMORY;
#endif
            s_ms = [s_dev newTextureWithDescriptor:td];
            td = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatDepth32Float width:tw
                                                                   height:th mipmapped:NO];
            td.textureType = MTLTextureType2DMultisample;
            td.sampleCount = SAMPLES;
            td.usage = MTLTextureUsageRenderTarget;
            td.storageMode = TILE_MEMORY;
            s_depth = [s_dev newTextureWithDescriptor:td];
            s_nsmall = 0;
            s_tw = tw;
            s_th = th;
        }
        s_fb_w = fb_w;
        s_fb_h = fb_h;
        s_sx = (float)tw / fb_w;
        s_sy = (float)th / fb_h;
        s_scale = s_sy;
        if (s_cb) {                                   /* (a frame never ended: as it is) */
            flush();
            end_pass(1);
            [s_cb commit];
        }
        dispatch_semaphore_wait(s_inflight, DISPATCH_TIME_FOREVER);
        s_cb = [s_q commandBuffer];
        {
            dispatch_semaphore_t sem = s_inflight;
            [s_cb addCompletedHandler:^(id<MTLCommandBuffer> b) { (void)b; dispatch_semaphore_signal(sem); }];
        }
        s_slot = (s_slot + 1) % NF;
        s_vused = 0;
        s_b.count = 0;
        begin_pass(MTLLoadActionClear, MTLLoadActionClear);
    }
}

int rdr_texture(const uint8_t *rgba, int w, int h)
{
    @autoreleasepool {
        MTLTextureDescriptor *td =
            [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatRGBA8Unorm width:w height:h
                                                           mipmapped:NO];
        id<MTLTexture> t = [s_dev newTextureWithDescriptor:td];
        NSUInteger i;
        [t replaceRegion:MTLRegionMake2D(0, 0, w, h) mipmapLevel:0 withBytes:rgba bytesPerRow:(NSUInteger)w * 4];
        for (i = 1; i < [s_tex count]; i++)
            if (s_tex[i] == [NSNull null]) {
                s_tex[i] = t;
                return (int)i;
            }
        [s_tex addObject:t];
        return (int)[s_tex count] - 1;
    }
}

void rdr_texture_free(int tex)
{
    if (tex > 0 && (NSUInteger)tex < [s_tex count]) {
        flush();                                      /* the gathered draw reads it */
        if (s_bound.mode >= 0)
            memset(s_bound.tex, -1, sizeof s_bound.tex);
        s_tex[tex] = [NSNull null];
    }
}

static void uniforms(const RdrState *st, Uniforms *u)
{
    int c, k;
    memset(u, 0, sizeof *u);
    for (c = 0; c < 2; c++) {
        u->cc[c * 2] = (simd_int4){ st->cc.rgb[c][0], st->cc.rgb[c][1], st->cc.rgb[c][2], st->cc.rgb[c][3] };
        u->cc[c * 2 + 1] = (simd_int4){ st->cc.a[c][0], st->cc.a[c][1], st->cc.a[c][2], st->cc.a[c][3] };
    }
    u->prim = (simd_float4){ st->prim[0], st->prim[1], st->prim[2], st->prim[3] };
    u->env = (simd_float4){ st->env[0], st->env[1], st->env[2], st->env[3] };
    u->fog = (simd_float4){ st->fog[0], st->fog[1], st->fog[2], st->fog[3] };
    u->blendc = (simd_float4){ st->blend[0], st->blend[1], st->blend[2], st->blend[3] };
    u->plod = st->prim_lod_frac;
    u->scale = s_scale;
    u->cycle = st->cycle;
    u->filter = st->filter;
    u->fog_blend = st->fog_blend;
    u->alpha_cmp = st->alpha_compare;
    u->balpha = st->blend_alpha;
    u->fb = (simd_float2){ s_fb_w, s_fb_h };
    u->fade = (simd_float2){ st->fade_from, st->fade_to };
    u->seed = (int)s_frames;
    u->lodn = st->lod_levels;
    for (k = 0; k < 10; k++) {
        const RdrTile *t = k < 2 ? &st->tile[k] : &st->lod[k - 2];
        if (k >= 2 && k - 2 >= st->lod_levels)
            break;
        if (!t->tex)
            continue;
        if (k < 2)
            u->ntex |= 1 << k;
        u->tile[k].org = (simd_float4){ t->s0, t->t0, t->sscale, t->tscale };
        u->tile[k].size = (simd_int4){ t->w, t->h, t->mask_s, t->mask_t };
        u->tile[k].wrap = (simd_int4){ t->clamp_s, t->clamp_t, t->mirror_s, t->mirror_t };
        u->tile[k].cl = (simd_int4){ t->clamp_w, t->clamp_h, 0, 0 };
    }
}

/* the gathered draw, encoded: what changed bound, then the draw */
static void flush(void)
{
    int k;
    if (!s_enc || !s_b.count)
        return;
    if (s_bound.mode != s_b.mode) {
        int m = s_b.mode;
        [s_enc setRenderPipelineState:s_pipe[m >> 3]];
        [s_enc setDepthStencilState:s_ds[(m >> 2) & 1][(m >> 1) & 1][m & 1]];
        s_bound.mode = m;
    }
    if (memcmp(s_bound.sc, s_b.sc, sizeof s_b.sc)) {
        memcpy(s_bound.sc, s_b.sc, sizeof s_b.sc);
        [s_enc setScissorRect:(MTLScissorRect){ (NSUInteger)s_b.sc[0], (NSUInteger)s_b.sc[1],
                                                (NSUInteger)(s_b.sc[2] - s_b.sc[0]),
                                                (NSUInteger)(s_b.sc[3] - s_b.sc[1]) }];
    }
    for (k = 0; k < RDR_NTEX; k++)
        if (s_bound.tex[k] != s_b.tex[k]) {
            id t = s_b.tex[k] ? s_tex[(NSUInteger)s_b.tex[k]] : nil;
            [s_enc setFragmentTexture:(t && t != [NSNull null]) ? t : s_dummy atIndex:(NSUInteger)k];
            s_bound.tex[k] = s_b.tex[k];
        }
    if (!s_bound.has_u || memcmp(&s_bound.u, &s_b.u, sizeof s_b.u)) {
        memcpy(&s_bound.u, &s_b.u, sizeof s_b.u);
        s_bound.has_u = 1;
        [s_enc setVertexBytes:&s_b.u length:sizeof s_b.u atIndex:1];
        [s_enc setFragmentBytes:&s_b.u length:sizeof s_b.u atIndex:1];
    }
    if (!s_bound.vb) {
        [s_enc setVertexBuffer:s_vb[s_slot] offset:0 atIndex:0];
        s_bound.vb = 1;
    }
    [s_enc drawPrimitives:MTLPrimitiveTypeTriangle vertexStart:s_b.first vertexCount:s_b.count];
    s_b.count = 0;
}

static void draw(const RdrState *st, const RdrVtx *v, int n, int depth)
{
    size_t bytes = (size_t)n * sizeof(RdrVtx);
    if (!s_enc || n <= 0)
        return;
    if (s_vused + bytes > s_vb[s_slot].length) {      /* a larger buffer: what is encoded keeps the old */
        flush();
        s_vb[s_slot] = [s_dev newBufferWithLength:2 * s_vb[s_slot].length + bytes
                                          options:MTLResourceStorageModeShared];
        s_vused = 0;
        s_bound.vb = 0;
    }
    /* the last draw's state again: straight into its run */
    if (!(s_b.count && depth == s_b.depth && !memcmp(st, &s_b.st, sizeof *st))) {
        Uniforms u;
        int sc[4], h[RDR_NTEX], k, mode;
        if (!rdr_scissor(st, s_sx, s_sy, s_tw, s_th, sc))
            return;
        mode = rdr_mode(st, depth);
        rdr_handles(st, h);
        for (k = 0; k < RDR_NTEX; k++)
            if (h[k] < 0 || (NSUInteger)h[k] >= [s_tex count])
                h[k] = 0;
        uniforms(st, &u);
        if (!s_b.count || mode != s_b.mode || memcmp(sc, s_b.sc, sizeof sc) || memcmp(h, s_b.tex, sizeof h) ||
            memcmp(&u, &s_b.u, sizeof u)) {
            flush();
            s_b.mode = mode;
            memcpy(s_b.sc, sc, sizeof sc);
            memcpy(s_b.tex, h, sizeof h);
            memcpy(&s_b.u, &u, sizeof u);    /* (whole, padding and all: compared so) */
            s_b.first = s_vused / sizeof(RdrVtx);
        }
        memcpy(&s_b.st, st, sizeof *st);
        s_b.depth = depth;
    }
    memcpy((char *)[s_vb[s_slot] contents] + s_vused, v, bytes);
    s_vused += bytes;
    s_b.count += (NSUInteger)n;
}

void rdr_triangles(const RdrState *st, const RdrVtx *v, int n)
{
    if (s_enc)
        draw(st, v, n, 1);
}

void rdr_rect(const RdrState *st, float x0, float y0, float x1, float y1, float s, float t, float dsdx,
              float dtdy, int fill, const float rgba[4])
{
    RdrVtx q[RDR_RECT_VTX];
    RdrState f;
    int n;
    if (!s_enc)
        return;
    n = rdr_rect_vertices(st, x0, y0, x1, y1, s, t, dsdx, dtdy, fill, rgba, s_sx, s_sy, &f, q);
    draw(&f, q, n, 0);
}

void rdr_clear_depth(void)
{
    if (!s_enc)
        return;
    flush();
#if TARGET_OS_IPHONE
    [s_enc setRenderPipelineState:s_far];
    [s_enc setDepthStencilState:s_ds[0][1][0]];
    [s_enc setScissorRect:(MTLScissorRect){ 0, 0, (NSUInteger)s_tw, (NSUInteger)s_th }];
    [s_enc drawPrimitives:MTLPrimitiveTypeTriangle vertexStart:0 vertexCount:3];
    s_bound.mode = -1;                                /* these are bound anew */
    s_bound.sc[0] = -1;
    memset(s_bound.tex, -1, sizeof s_bound.tex);
#else
    end_pass(0);
    begin_pass(MTLLoadActionLoad, MTLLoadActionClear);
#endif
}

/* a whole picture drawn into what e draws into, bilinear */
static void quad(id<MTLRenderCommandEncoder> e, id<MTLRenderPipelineState> pipe, id<MTLTexture> from)
{
    [e setRenderPipelineState:pipe];
    [e setVertexBytes:rdr_whole length:sizeof rdr_whole atIndex:0];
    [e setFragmentTexture:from atIndex:0];
    [e drawPrimitives:MTLPrimitiveTypeTriangleStrip vertexStart:0 vertexCount:4];
}

static void small_draw(id<MTLTexture> to, id<MTLTexture> from)
{
    MTLRenderPassDescriptor *p = [MTLRenderPassDescriptor renderPassDescriptor];
    id<MTLRenderCommandEncoder> e;
    p.colorAttachments[0].texture = to;
    p.colorAttachments[0].loadAction = MTLLoadActionDontCare;
    p.colorAttachments[0].storeAction = MTLStoreActionStore;
    e = [s_cb renderCommandEncoderWithDescriptor:p];
    quad(e, s_blit, from);
    [e endEncoding];
}

/* The pass ends as a frame does, and another begins with the blurred picture */
void rdr_blur(void)
{
    int k;
    if (!s_enc)
        return;
    @autoreleasepool {
        flush();
        end_pass(1);
        if (!s_nsmall) {
            int size[RDR_BLUR_MOST][2];
            s_nsmall = rdr_blur_sizes(s_tw, s_th, size);
            for (k = 0; k < RDR_BLUR_MOST; k++) {
                MTLTextureDescriptor *td;
                s_small[k] = nil;
                if (k >= s_nsmall)
                    continue;
                td = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatBGRA8Unorm
                                                                        width:(NSUInteger)size[k][0]
                                                                       height:(NSUInteger)size[k][1] mipmapped:NO];
                td.usage = MTLTextureUsageRenderTarget | MTLTextureUsageShaderRead;
                td.storageMode = MTLStorageModePrivate;
                s_small[k] = [s_dev newTextureWithDescriptor:td];
            }
        }
        for (k = 0; k < s_nsmall; k++)
            small_draw(s_small[k], k ? s_small[k - 1] : s_color);
        for (k = s_nsmall - 1; k > 0; k--)
            small_draw(s_small[k - 1], s_small[k]);
        begin_pass(MTLLoadActionClear, MTLLoadActionClear);
        [s_enc setDepthStencilState:s_ds[0][0][0]];
        quad(s_enc, s_blit_ms, s_small[0]);           /* (begin_pass has told that nothing is bound) */
    }
}

void rdr_frame_end(void)
{
    @autoreleasepool {
        id<CAMetalDrawable> dr = s_next;
        if (!s_enc)
            return;
        flush();
        end_pass(1);
        s_next = nil;
        if (dr) {
            MTLRenderPassDescriptor *p = [MTLRenderPassDescriptor renderPassDescriptor];
            id<MTLRenderCommandEncoder> e;
            p.colorAttachments[0].texture = dr.texture;
            p.colorAttachments[0].loadAction = MTLLoadActionClear;
            p.colorAttachments[0].clearColor = MTLClearColorMake(0, 0, 0, 1);
            p.colorAttachments[0].storeAction = MTLStoreActionStore;
            e = [s_cb renderCommandEncoderWithDescriptor:p];
            quad(e, s_blit, s_color);
            [e endEncoding];
            if (getenv("SBK_STATS")) {     /* the frames the screen showed */
                if (sbk_frames_shown < 0)
                    sbk_frames_shown = 0;
#if TARGET_OS_SIMULATOR                 /* (no presented time there: each frame handed over) */
                __atomic_add_fetch(&sbk_frames_shown, 1, __ATOMIC_RELAXED);
#else
                [dr addPresentedHandler:^(id<MTLDrawable> d) {
                    if (d.presentedTime > 0)
                        __atomic_add_fetch(&sbk_frames_shown, 1, __ATOMIC_RELAXED);
                }];
#endif
            }
            [s_cb presentDrawable:dr];
        }
        [s_cb commit];
        s_cb = nil;
    }
}

/* the last frame read back (for screenshots only: it waits for the GPU) */
const uint32_t *rdr_frame_pixels(int *w, int *h)
{
    @autoreleasepool {
        id<MTLCommandBuffer> cb;
        id<MTLBlitCommandEncoder> bl;
        id<MTLBuffer> buf;
        if (!s_color) {
            *w = *h = 0;
            return NULL;
        }
        buf = [s_dev newBufferWithLength:(NSUInteger)s_tw * s_th * 4 options:MTLResourceStorageModeShared];
        cb = [s_q commandBuffer];
        bl = [cb blitCommandEncoder];
        [bl copyFromTexture:s_color sourceSlice:0 sourceLevel:0 sourceOrigin:MTLOriginMake(0, 0, 0)
                 sourceSize:MTLSizeMake(s_tw, s_th, 1) toBuffer:buf destinationOffset:0
        destinationBytesPerRow:(NSUInteger)s_tw * 4 destinationBytesPerImage:(NSUInteger)s_tw * s_th * 4];
        [bl endEncoding];
        [cb commit];
        [cb waitUntilCompleted];
        if (s_px_w * s_px_h < s_tw * s_th)
            s_pixels = (uint32_t *)realloc(s_pixels, (size_t)s_tw * s_th * 4);
        memcpy(s_pixels, [buf contents], (size_t)s_tw * s_th * 4);   /* BGRA = 0xAARRGGBB little-endian */
        s_px_w = *w = s_tw;
        s_px_h = *h = s_th;
        return s_pixels;
    }
}
