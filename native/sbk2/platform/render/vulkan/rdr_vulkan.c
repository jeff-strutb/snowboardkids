/* rdr_vulkan.c: the renderer interface (render/rdr.h) on Vulkan (Linux and Android; Windows
 * and macOS, through MoltenVK, can be built with it too).
 *
 * rdr_metal.m's design, call for call: the frame is drawn offscreen, 4 samples to a
 * pixel, with a depth buffer, at the window's resolution and shape; the colour combiner, the tiles' wrap, mirror and mask rules and the
 * alpha compare run in the fragment shader (shaders/draw.frag) from each draw's state;
 * the blender's modes are fixed-function blends; a finished frame is put into the
 * window pixel on pixel.
 *
 * Plain Vulkan 1.0. On Linux its library is looked for when the renderer starts, so that the
 * game can say what is missing on a machine without it, where the system would only refuse
 * to run a program linked to it.
 *
 * The draws that follow one another with the same state are
 * one (rdr_batch.h). A draw's state goes through a dynamic uniform buffer, its
 * vertices through a ring, its ten textures through a descriptor set from a
 * pool; depth test, depth write and blend are pipeline state: one pipeline per
 * combination, made on first use. Two frames are in flight, each with its
 * command buffers, rings and pool, so the game's thread does not wait for the
 * GPU to finish one before it records the next; a texture freed while a frame
 * may still read it is destroyed once that frame has finished.
 *
 * The shaders are in rdr_vk_spv.h as SPIR-V: after a change to one in shaders/, run
 * shaders/build.sh (it needs glslangValidator) and keep what it writes.
 *
 * The window surface is the one part of the system's own: the SDL window on Linux
 * (host/linux makes it), an HWND on Windows, the host's CAMetalLayer on macOS, the
 * activity's ANativeWindow on Android. Without a window frames are drawn and read back for
 * screenshots, nothing is shown.
 *
 * What is Android's own:
 *   the window   comes and goes while the program runs (rdr_window, rdr_window_gone); the
 *                surface is made from the one there is when a picture is wanted
 *   turned       a phone's display stays upright when the phone is held sideways. The frame
 *                is put into the window's image turned (blit_turned.vert), so that the system
 *                can show it as it is and need not turn it with a pass of its own
 *   one pass     its GPUs draw a tile of the picture at a time in memory of their own. All of a
 *                frame is one pass there, the depth cleared within it, so that the 4 samples
 *                and the depth never leave that memory and take none of the phone's */
#if defined(__APPLE__)
#define VK_USE_PLATFORM_METAL_EXT
#endif
#if defined(__linux__)
#define VK_NO_PROTOTYPES                              /* found when the renderer starts (functions_find) */
#endif
#if defined(__ANDROID__)
#define VK_USE_PLATFORM_ANDROID_KHR
#define ONE_PASS 1
#else
#define ONE_PASS 0
#endif
#include <vulkan/vulkan.h>
#include <stddef.h>
#include <stdio.h>
#include <math.h>
#include <stdlib.h>
#include <string.h>
#include "../rdr.h"
#include "../rdr_batch.h"
#include "host.h"
#include "rdr_vk_spv.h"

#if defined(_WIN32)
/* the program's module, and the surface's create-info spelled field for field
 * VkWin32SurfaceCreateInfoKHR, so this file needs no windows.h */
__declspec(dllimport) void *__stdcall GetModuleHandleA(const char *name);
typedef struct sbk_win32_surface_info {
    VkStructureType sType;
    const void     *pNext;
    VkFlags         flags;
    void           *hinstance;
    void           *hwnd;
} sbk_win32_surface_info;
typedef VkResult (VKAPI_PTR *sbk_create_win32_surface)(VkInstance, const sbk_win32_surface_info *,
                                                      const VkAllocationCallbacks *, VkSurfaceKHR *);
#define SBK_STRUCTURE_TYPE_WIN32_SURFACE_CREATE_INFO_KHR ((VkStructureType)1000009000)
#define SBK_KHR_WIN32_SURFACE_EXTENSION_NAME "VK_KHR_win32_surface"
#elif defined(__ANDROID__)
/* a failure told to the player, after which the game ends (host/android) */
void host_android_fail(const char *text);
#elif defined(__linux__)
/* the Linux host (host/linux): the instance extensions its window's surface
 * needs (X11's or Wayland's), and the surface, made by SDL */
int host_linux_vk_extensions(const char *const **names, uint32_t *n);
int host_linux_vk_surface(void *window, void *instance, void *surface);
/* a failure told to the player, after which the game ends */
void host_linux_fail(const char *text);
#endif

#if defined(__linux__)
#include <dlfcn.h>
#if defined(__ANDROID__)
#include <android/api-level.h>
#define VK_LIBRARY "libvulkan.so"
#define FUNCTIONS_MORE(F) F(vkCmdClearAttachments) F(vkCreateAndroidSurfaceKHR) F(vkDestroySurfaceKHR)
#else
#define VK_LIBRARY "libvulkan.so.1"
#define FUNCTIONS_MORE(F)
#endif
#define FUNCTIONS(F) FUNCTIONS_MORE(F) \
    F(vkAcquireNextImageKHR) F(vkAllocateCommandBuffers) F(vkAllocateDescriptorSets) F(vkAllocateMemory) \
    F(vkBeginCommandBuffer) F(vkBindBufferMemory) F(vkBindImageMemory) F(vkCmdBeginRenderPass) \
    F(vkCmdBindDescriptorSets) F(vkCmdBindPipeline) F(vkCmdBindVertexBuffers) F(vkCmdBlitImage) F(vkCmdCopyBufferToImage) \
    F(vkCmdCopyImageToBuffer) F(vkCmdDraw) F(vkCmdEndRenderPass) F(vkCmdPipelineBarrier) F(vkCmdPushConstants) \
    F(vkCmdSetScissor) F(vkCmdSetViewport) F(vkCreateBuffer) F(vkCreateCommandPool) F(vkCreateDescriptorPool) \
    F(vkCreateDescriptorSetLayout) F(vkCreateDevice) F(vkCreateFence) F(vkCreateFramebuffer) \
    F(vkCreateGraphicsPipelines) F(vkCreateImage) F(vkCreateImageView) F(vkCreateInstance) \
    F(vkCreatePipelineLayout) F(vkCreateRenderPass) F(vkCreateSampler) F(vkCreateSemaphore) \
    F(vkCreateShaderModule) F(vkCreateSwapchainKHR) F(vkDestroyBuffer) F(vkDestroyFramebuffer) F(vkDestroyImage) \
    F(vkDestroyImageView) F(vkDestroyPipeline) F(vkDestroyRenderPass) F(vkDestroySemaphore) \
    F(vkDestroySwapchainKHR) F(vkDeviceWaitIdle) F(vkEndCommandBuffer) \
    F(vkEnumerateDeviceExtensionProperties) F(vkEnumerateInstanceExtensionProperties) \
    F(vkEnumeratePhysicalDevices) F(vkFreeCommandBuffers) F(vkFreeMemory) F(vkGetBufferMemoryRequirements) \
    F(vkGetDeviceQueue) F(vkGetImageMemoryRequirements) F(vkGetPhysicalDeviceFeatures) \
    F(vkGetPhysicalDeviceFormatProperties) F(vkGetPhysicalDeviceMemoryProperties) \
    F(vkGetPhysicalDeviceProperties) F(vkGetPhysicalDeviceQueueFamilyProperties) \
    F(vkGetPhysicalDeviceSurfaceCapabilitiesKHR) F(vkGetPhysicalDeviceSurfaceFormatsKHR) \
    F(vkGetPhysicalDeviceSurfaceSupportKHR) F(vkGetSwapchainImagesKHR) F(vkMapMemory) F(vkQueuePresentKHR) \
    F(vkQueueSubmit) F(vkQueueWaitIdle) F(vkResetCommandBuffer) F(vkResetDescriptorPool) F(vkResetFences) \
    F(vkUpdateDescriptorSets) F(vkWaitForFences)
#define F(name) static PFN_##name name;
FUNCTIONS(F)
#undef F

/* the loader's library, which exports all of these: 1 when they are there */
static int functions_find(void)
{
    void *lib = dlopen(VK_LIBRARY, RTLD_NOW | RTLD_LOCAL);
    if (!lib) {
        fprintf(stderr, "rdr_vulkan: %s\n", dlerror());
        return 0;
    }
#define F(name) \
    if (!(name = (PFN_##name)dlsym(lib, #name))) { \
        fprintf(stderr, "rdr_vulkan: no " #name "\n"); \
        return 0; \
    }
    FUNCTIONS(F)
#undef F
    return 1;
}
#endif

/* ---- the draw's state: shaders/draw_u.glsl, std140 -------------------------------------- */
typedef struct TileU { float org[4]; int32_t size[4], wrap[4], cl[4]; } TileU;
typedef struct U {
    int32_t cc[4][4];
    float prim[4], env[4], fog[4], blendc[4];
    float plod, scale;                                /* scale: target pixels to one of the picture's */
    int32_t cycle, filter, fog_blend, alpha_cmp, ntex, balpha, lodn, seed;
    float fb[2];
    TileU tile[10];
    float fade[4];                                    /* the far distance: from, to */
} U;
_Static_assert(offsetof(U, prim) == 64 && offsetof(U, plod) == 128 && offsetof(U, fb) == 168 &&
               offsetof(U, tile) == 176 && offsetof(U, fade) == 816 && sizeof(U) == 832, "U must match draw_u.glsl");

#define SAMPLES   VK_SAMPLE_COUNT_4_BIT               /* multisampling: the console's edge coverage */
#define FMT       VK_FORMAT_B8G8R8A8_UNORM
#define RING_SIZE (16u << 20)
#define MAX_SETS  8192                                /* draws with their own textures, a frame */
#define NTEX      RDR_NTEX
#define FRAMES    2                                   /* in flight */

typedef struct vtex { VkImage image; VkDeviceMemory mem; VkImageView view; int w, h; } vtex;
typedef struct ring { VkBuffer buf; VkDeviceMemory mem; uint8_t *map; VkDeviceSize used; } ring;
typedef struct upstage { VkBuffer b; VkDeviceMemory m; } upstage;

/* what one frame in flight holds */
typedef struct vframe {
    VkCommandBuffer cmd, upcmd;                       /* its drawing, its texture uploads */
    VkFence         fence;
    VkSemaphore     acquire;
    int             submitted;                        /* the fence is to be waited for */
    ring            ubo, vtx;
    VkDescriptorPool pool;                            /* its draws' texture sets */
    VkDescriptorSet set_ubo;
    vtex           *dead;                             /* textures freed, and uploads' staging buffers: */
    int             ndead, capdead;                   /* destroyed once it has finished */
    upstage        *upst;
    int             nupst, capupst;
} vframe;

static VkInstance       s_inst;
static VkPhysicalDevice s_phys;
static VkDevice         s_dev;
static VkQueue          s_queue;
static uint32_t         s_qfam;
static VkPhysicalDeviceMemoryProperties s_memprops;
static VkDeviceSize     s_ubo_align;
static int              s_depth_clamp;

static VkCommandPool    s_pool;
static vframe           s_f[FRAMES];
static vframe          *s_fr = s_f;                   /* the one being filled, or filled last */
static int              s_open;                       /* s_fr is being filled: waited for, emptied */
static int              s_recording, s_in_pass;

/* the targets: s_ms (multisampled colour) and s_dep resolve into s_color */
static VkImage          s_ms, s_dep, s_color;
static VkDeviceMemory   s_ms_mem, s_dep_mem, s_color_mem;
static VkImageView      s_ms_view, s_dep_view, s_color_view;
static VkFormat         s_dep_fmt;
static VkRenderPass     s_pass[2];                   /* colour cleared (a frame's start) / loaded; depth always cleared */
static VkFramebuffer    s_fb;
static int              s_tw, s_th;                  /* the target's size */
static float            s_fb_w, s_fb_h;               /* the picture's size, in its own pixels */
static float            s_scale = 1, s_sx = 1, s_sy = 1;   /* target pixels to one of the picture's: across, down */

static VkDescriptorSetLayout s_lay_ubo, s_lay_tex, s_lay_blit;
static VkPipelineLayout s_playout, s_blit_layout;
static VkDescriptorPool s_pool_fixed;
static VkDescriptorSet  s_set_blit, s_set_last;
static VkDescriptorSet  s_set_blur;                   /* the blur's largest picture (rdr_blur), */
static VkPipeline       s_blur;                       /* and what draws it into the frame's samples */
static VkImage          s_small[RDR_BLUR_MOST];       /* its pictures, made when there is one */
static VkDeviceMemory   s_small_mem[RDR_BLUR_MOST];
static VkImageView      s_small_view;                 /* the largest's */
static int              s_small_size[RDR_BLUR_MOST][2], s_nsmall;
static int              s_last_tex[NTEX];
static VkSampler        s_nearest, s_linear;
static VkShaderModule   s_vs, s_fs, s_bvs, s_bfs;
static VkPipeline       s_pipes[5][2][2][2];          /* [blend 0..3, alpha-to-coverage 4][test][write][decal] */
static VkPipeline       s_blit;
static VkFormat         s_blit_fmt;
static VkRenderPass     s_blit_pass;

static vtex            *s_tex;                        /* handle -> texture; [0]: the empty 1x1 */
static int              s_ntex, s_captex;
static void            *s_window;                     /* the host's window (rdr_window) */
static VkSurfaceKHR     s_surface;
static VkSwapchainKHR   s_swap;
static VkImage         *s_swap_img;
static VkImageView     *s_swap_view;
static VkFramebuffer   *s_swap_fb;
static uint32_t         s_nswap, s_swap_w, s_swap_h;
static uint32_t         s_win_w, s_win_h;             /* the window's size it was made for (the same, unless turned) */
#if defined(__ANDROID__)
static VkSurfaceTransformFlagBitsKHR s_turn;          /* how the swapchain's images are turned, */
static VkSurfaceTransformFlagBitsKHR s_turn_now;      /* and how they should be (window_size) */
#endif
static VkSemaphore     *s_sem_done;                   /* one per swapchain image, as a present may still hold it */
static int              s_shows;                      /* the window's next image is taken (rdr_wait): */
static uint32_t         s_image;                      /* this one */
static uint32_t         s_frames;                     /* the noise's seed */

static VkBuffer         s_read_buf;
static VkDeviceMemory   s_read_mem;
static uint8_t         *s_read_map;
static VkDeviceSize     s_read_size;
static uint32_t        *s_pixels;

#define VK_OK(x) vk_check((x), #x)
static int vk_check(VkResult r, const char *what)
{
    if (r != VK_SUCCESS)
        fprintf(stderr, "rdr_vulkan: %s: %d\n", what, (int)r);
    return r == VK_SUCCESS;
}

int rdr_presents(void) { return 1; }

/* the host's window, on the main thread when it opens; the surface is made
 * from it when the renderer starts */
void rdr_window(void)
{
    s_window = host_window_handle();
}

#ifdef SBK_PHONE
static void surface_drop(void);

void rdr_window_gone(void)
{
    s_window = NULL;
    surface_drop();
}
#endif

/* ---- memory ---------------------------------------------------------------------------- */
static uint32_t mem_type(uint32_t bits, VkMemoryPropertyFlags want)
{
    uint32_t i;
    for (i = 0; i < s_memprops.memoryTypeCount; i++)
        if ((bits & (1u << i)) && (s_memprops.memoryTypes[i].propertyFlags & want) == want)
            return i;
    return UINT32_MAX;
}

/* more: what the memory should be besides the device's own, when there is such */
static int alloc_bind_image(VkImage img, VkDeviceMemory *mem, VkMemoryPropertyFlags more)
{
    VkMemoryRequirements rq;
    VkMemoryAllocateInfo ai = { VK_STRUCTURE_TYPE_MEMORY_ALLOCATE_INFO };
    vkGetImageMemoryRequirements(s_dev, img, &rq);
    ai.allocationSize = rq.size;
    ai.memoryTypeIndex = mem_type(rq.memoryTypeBits, VK_MEMORY_PROPERTY_DEVICE_LOCAL_BIT | more);
    if (ai.memoryTypeIndex == UINT32_MAX && more)
        ai.memoryTypeIndex = mem_type(rq.memoryTypeBits, VK_MEMORY_PROPERTY_DEVICE_LOCAL_BIT);
    if (ai.memoryTypeIndex == UINT32_MAX)
        ai.memoryTypeIndex = mem_type(rq.memoryTypeBits, 0);
    if (ai.memoryTypeIndex == UINT32_MAX || !VK_OK(vkAllocateMemory(s_dev, &ai, NULL, mem)))
        return 0;
    return VK_OK(vkBindImageMemory(s_dev, img, *mem, 0));
}

static int make_buffer(VkDeviceSize size, VkBufferUsageFlags usage, VkBuffer *buf, VkDeviceMemory *mem, void **map)
{
    VkBufferCreateInfo bi = { VK_STRUCTURE_TYPE_BUFFER_CREATE_INFO };
    VkMemoryRequirements rq;
    VkMemoryAllocateInfo ai = { VK_STRUCTURE_TYPE_MEMORY_ALLOCATE_INFO };
    bi.size = size;
    bi.usage = usage;
    bi.sharingMode = VK_SHARING_MODE_EXCLUSIVE;
    if (!VK_OK(vkCreateBuffer(s_dev, &bi, NULL, buf)))
        return 0;
    vkGetBufferMemoryRequirements(s_dev, *buf, &rq);
    ai.allocationSize = rq.size;
    ai.memoryTypeIndex = mem_type(rq.memoryTypeBits,
                                  VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT | VK_MEMORY_PROPERTY_HOST_COHERENT_BIT);
    if (ai.memoryTypeIndex == UINT32_MAX || !VK_OK(vkAllocateMemory(s_dev, &ai, NULL, mem)))
        return 0;
    vkBindBufferMemory(s_dev, *buf, *mem, 0);
    return map ? VK_OK(vkMapMemory(s_dev, *mem, 0, size, 0, map)) : 1;
}

static int make_ring(ring *r, VkBufferUsageFlags usage)
{
    void *m = NULL;
    if (!make_buffer(RING_SIZE, usage, &r->buf, &r->mem, &m))
        return 0;
    r->map = (uint8_t *)m;
    r->used = 0;
    return 1;
}

/* room for n bytes in this frame's ring: the offset, or -1 when it is used up */
static long ring_take(ring *r, VkDeviceSize n, VkDeviceSize align)
{
    VkDeviceSize o = (r->used + align - 1) / align * align;
    if (o + n > RING_SIZE)
        return -1;
    r->used = o + n;
    return (long)o;
}

static void barrier(VkCommandBuffer c, VkImage img, VkImageAspectFlags aspect, VkImageLayout from, VkImageLayout to,
                    VkAccessFlags src_acc, VkAccessFlags dst_acc, VkPipelineStageFlags src_st,
                    VkPipelineStageFlags dst_st)
{
    VkImageMemoryBarrier b = { VK_STRUCTURE_TYPE_IMAGE_MEMORY_BARRIER };
    b.oldLayout = from;
    b.newLayout = to;
    b.srcAccessMask = src_acc;
    b.dstAccessMask = dst_acc;
    b.srcQueueFamilyIndex = b.dstQueueFamilyIndex = VK_QUEUE_FAMILY_IGNORED;
    b.image = img;
    b.subresourceRange.aspectMask = aspect;
    b.subresourceRange.levelCount = 1;
    b.subresourceRange.layerCount = 1;
    vkCmdPipelineBarrier(c, src_st, dst_st, 0, 0, NULL, 0, NULL, 1, &b);
}

/* commands of their own, waited for (texture uploads, read-backs) */
static VkCommandBuffer once_begin(void)
{
    VkCommandBufferAllocateInfo ai = { VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO };
    VkCommandBufferBeginInfo bi = { VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO };
    VkCommandBuffer c;
    ai.commandPool = s_pool;
    ai.level = VK_COMMAND_BUFFER_LEVEL_PRIMARY;
    ai.commandBufferCount = 1;
    vkAllocateCommandBuffers(s_dev, &ai, &c);
    bi.flags = VK_COMMAND_BUFFER_USAGE_ONE_TIME_SUBMIT_BIT;
    vkBeginCommandBuffer(c, &bi);
    return c;
}

static void once_end(VkCommandBuffer c)
{
    VkSubmitInfo si = { VK_STRUCTURE_TYPE_SUBMIT_INFO };
    vkEndCommandBuffer(c);
    si.commandBufferCount = 1;
    si.pCommandBuffers = &c;
    vkQueueSubmit(s_queue, 1, &si, VK_NULL_HANDLE);
    vkQueueWaitIdle(s_queue);
    vkFreeCommandBuffers(s_dev, s_pool, 1, &c);
}

static VkImageView make_view(VkImage img, VkFormat fmt, VkImageAspectFlags aspect)
{
    VkImageViewCreateInfo vi = { VK_STRUCTURE_TYPE_IMAGE_VIEW_CREATE_INFO };
    VkImageView v = VK_NULL_HANDLE;
    vi.image = img;
    vi.viewType = VK_IMAGE_VIEW_TYPE_2D;
    vi.format = fmt;
    vi.subresourceRange.aspectMask = aspect;
    vi.subresourceRange.levelCount = 1;
    vi.subresourceRange.layerCount = 1;
    vkCreateImageView(s_dev, &vi, NULL, &v);
    return v;
}

static int make_image(int w, int h, VkFormat fmt, VkSampleCountFlagBits samples, VkImageUsageFlags usage,
                      VkImage *img, VkDeviceMemory *mem)
{
    VkImageCreateInfo ii = { VK_STRUCTURE_TYPE_IMAGE_CREATE_INFO };
    ii.imageType = VK_IMAGE_TYPE_2D;
    ii.format = fmt;
    ii.extent.width = (uint32_t)w;
    ii.extent.height = (uint32_t)h;
    ii.extent.depth = 1;
    ii.mipLevels = 1;
    ii.arrayLayers = 1;
    ii.samples = samples;
    ii.tiling = VK_IMAGE_TILING_OPTIMAL;
    ii.usage = usage;
    ii.initialLayout = VK_IMAGE_LAYOUT_UNDEFINED;
    return VK_OK(vkCreateImage(s_dev, &ii, NULL, img)) &&
           alloc_bind_image(*img, mem, usage & VK_IMAGE_USAGE_TRANSIENT_ATTACHMENT_BIT
                                           ? VK_MEMORY_PROPERTY_LAZILY_ALLOCATED_BIT : 0);
}

/* ---- textures -------------------------------------------------------------------------- */
static void tex_destroy(vtex *t)
{
    if (t->view)
        vkDestroyImageView(s_dev, t->view, NULL);
    if (t->image)
        vkDestroyImage(s_dev, t->image, NULL);
    if (t->mem)
        vkFreeMemory(s_dev, t->mem, NULL);
    memset(t, 0, sizeof *t);
}

static void frame_open(void);

/* ---- the frame's texture uploads ---------------------------------------------------------- */
/* A texture's upload is recorded into a command buffer of its own and
 * submitted with the frame, ahead of the frame's drawing (rdr_frame_end): one
 * submission a frame, where a submission and a wait for the whole queue a
 * texture held the game's thread for every texture it met.  The staging
 * buffers are freed once the frame that carried them has finished. */
static int              s_up_rec;                 /* s_fr->upcmd is recording */

static VkCommandBuffer up_begin(void)
{
    VkCommandBufferBeginInfo bi = { VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO };
    if (s_up_rec)
        return s_fr->upcmd;
    frame_open();
    vkResetCommandBuffer(s_fr->upcmd, 0);
    bi.flags = VK_COMMAND_BUFFER_USAGE_ONE_TIME_SUBMIT_BIT;
    vkBeginCommandBuffer(s_fr->upcmd, &bi);
    s_up_rec = 1;
    return s_fr->upcmd;
}

static void up_keep(VkBuffer b, VkDeviceMemory m)
{
    vframe *f = s_fr;
    if (f->nupst == f->capupst) {
        f->capupst = f->capupst ? f->capupst * 2 : 64;
        f->upst = (upstage *)realloc(f->upst, sizeof *f->upst * (size_t)f->capupst);
    }
    f->upst[f->nupst].b = b;
    f->upst[f->nupst].m = m;
    f->nupst++;
}

static int tex_make(vtex *t, const uint8_t *rgba, int w, int h)
{
    VkBuffer sb;
    VkDeviceMemory sm;
    void *map;
    VkCommandBuffer c;
    VkBufferImageCopy cp;
    size_t n = (size_t)w * (size_t)h * 4;
    memset(t, 0, sizeof *t);
    if (!make_image(w, h, VK_FORMAT_R8G8B8A8_UNORM, VK_SAMPLE_COUNT_1_BIT,
                    VK_IMAGE_USAGE_SAMPLED_BIT | VK_IMAGE_USAGE_TRANSFER_DST_BIT, &t->image, &t->mem))
        return 0;
    if (!make_buffer(n, VK_BUFFER_USAGE_TRANSFER_SRC_BIT, &sb, &sm, &map)) {
        tex_destroy(t);
        return 0;
    }
    memcpy(map, rgba, n);
    c = up_begin();
    barrier(c, t->image, VK_IMAGE_ASPECT_COLOR_BIT, VK_IMAGE_LAYOUT_UNDEFINED, VK_IMAGE_LAYOUT_TRANSFER_DST_OPTIMAL,
            0, VK_ACCESS_TRANSFER_WRITE_BIT, VK_PIPELINE_STAGE_TOP_OF_PIPE_BIT, VK_PIPELINE_STAGE_TRANSFER_BIT);
    memset(&cp, 0, sizeof cp);
    cp.imageSubresource.aspectMask = VK_IMAGE_ASPECT_COLOR_BIT;
    cp.imageSubresource.layerCount = 1;
    cp.imageExtent.width = (uint32_t)w;
    cp.imageExtent.height = (uint32_t)h;
    cp.imageExtent.depth = 1;
    vkCmdCopyBufferToImage(c, sb, t->image, VK_IMAGE_LAYOUT_TRANSFER_DST_OPTIMAL, 1, &cp);
    barrier(c, t->image, VK_IMAGE_ASPECT_COLOR_BIT, VK_IMAGE_LAYOUT_TRANSFER_DST_OPTIMAL,
            VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL, VK_ACCESS_TRANSFER_WRITE_BIT, VK_ACCESS_SHADER_READ_BIT,
            VK_PIPELINE_STAGE_TRANSFER_BIT, VK_PIPELINE_STAGE_FRAGMENT_SHADER_BIT);
    up_keep(sb, sm);
    t->view = make_view(t->image, VK_FORMAT_R8G8B8A8_UNORM, VK_IMAGE_ASPECT_COLOR_BIT);
    t->w = w;
    t->h = h;
    return t->view != VK_NULL_HANDLE;
}

int rdr_texture(const uint8_t *rgba, int w, int h)
{
    int i;
    if (!s_dev || w <= 0 || h <= 0)
        return 0;
    for (i = 1; i < s_ntex; i++)
        if (!s_tex[i].image)
            break;
    if (i == s_ntex) {
        if (s_ntex == s_captex) {
            s_captex = s_captex ? s_captex * 2 : 256;
            s_tex = (vtex *)realloc(s_tex, sizeof *s_tex * (size_t)s_captex);
        }
        memset(&s_tex[s_ntex++], 0, sizeof *s_tex);
    }
    if (!tex_make(&s_tex[i], rgba, w, h))
        return 0;
    return i;
}

static void flush(void);

void rdr_texture_free(int tex)
{
    vframe *f = s_fr;
    if (tex <= 0 || tex >= s_ntex || !s_tex[tex].image)
        return;
    flush();                                         /* its handle may be another texture's next */
    if (f->ndead == f->capdead) {
        f->capdead = f->capdead ? f->capdead * 2 : 64;
        f->dead = (vtex *)realloc(f->dead, sizeof *f->dead * (size_t)f->capdead);
    }
    f->dead[f->ndead++] = s_tex[tex];                /* this frame may still read it */
    memset(&s_tex[tex], 0, sizeof s_tex[tex]);
    s_set_last = VK_NULL_HANDLE;
}

/* a finished frame's freed textures and staging buffers */
static void reap(vframe *f)
{
    int i;
    for (i = 0; i < f->ndead; i++)
        tex_destroy(&f->dead[i]);
    for (i = 0; i < f->nupst; i++) {
        vkDestroyBuffer(s_dev, f->upst[i].b, NULL);
        vkFreeMemory(s_dev, f->upst[i].m, NULL);
    }
    f->ndead = f->nupst = 0;
}

/* ---- targets ------------------------------------------------------------------------------ */
/* the blur's pictures let go (the GPU is done with them) */
static void small_destroy(void)
{
    int k;
    if (s_small_view)
        vkDestroyImageView(s_dev, s_small_view, NULL);
    for (k = 0; k < RDR_BLUR_MOST; k++) {
        if (s_small[k])
            vkDestroyImage(s_dev, s_small[k], NULL);
        if (s_small_mem[k])
            vkFreeMemory(s_dev, s_small_mem[k], NULL);
        s_small[k] = VK_NULL_HANDLE;
        s_small_mem[k] = VK_NULL_HANDLE;
    }
    s_small_view = VK_NULL_HANDLE;
    s_nsmall = 0;
}

static void targets_destroy(void)
{
    if (!s_color)
        return;
    vkDeviceWaitIdle(s_dev);
    small_destroy();
    vkDestroyFramebuffer(s_dev, s_fb, NULL);
    vkDestroyImageView(s_dev, s_ms_view, NULL);
    vkDestroyImageView(s_dev, s_dep_view, NULL);
    vkDestroyImageView(s_dev, s_color_view, NULL);
    vkDestroyImage(s_dev, s_ms, NULL);
    vkDestroyImage(s_dev, s_dep, NULL);
    vkDestroyImage(s_dev, s_color, NULL);
    vkFreeMemory(s_dev, s_ms_mem, NULL);
    vkFreeMemory(s_dev, s_dep_mem, NULL);
    vkFreeMemory(s_dev, s_color_mem, NULL);
    s_color = VK_NULL_HANDLE;
}

static int targets_make(int w, int h)
{
    VkFramebufferCreateInfo fi = { VK_STRUCTURE_TYPE_FRAMEBUFFER_CREATE_INFO };
    VkImageView at[3];
    VkDescriptorImageInfo di;
    VkWriteDescriptorSet wr = { VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET };
    VkCommandBuffer c;
    const VkImageUsageFlags kept = ONE_PASS ? VK_IMAGE_USAGE_TRANSIENT_ATTACHMENT_BIT : 0;   /* (nowhere: tiles) */
    targets_destroy();
    if (!make_image(w, h, FMT, SAMPLES, VK_IMAGE_USAGE_COLOR_ATTACHMENT_BIT | kept, &s_ms, &s_ms_mem) ||
        !make_image(w, h, s_dep_fmt, SAMPLES, VK_IMAGE_USAGE_DEPTH_STENCIL_ATTACHMENT_BIT | kept, &s_dep, &s_dep_mem) ||
        !make_image(w, h, FMT, VK_SAMPLE_COUNT_1_BIT,
                    VK_IMAGE_USAGE_COLOR_ATTACHMENT_BIT | VK_IMAGE_USAGE_SAMPLED_BIT | VK_IMAGE_USAGE_TRANSFER_SRC_BIT,
                    &s_color, &s_color_mem))
        return 0;
    s_ms_view = make_view(s_ms, FMT, VK_IMAGE_ASPECT_COLOR_BIT);
    s_dep_view = make_view(s_dep, s_dep_fmt, VK_IMAGE_ASPECT_DEPTH_BIT);
    s_color_view = make_view(s_color, FMT, VK_IMAGE_ASPECT_COLOR_BIT);
    /* the layouts the passes start from: colour attachment, depth attachment,
     * and the resolved frame as the blit and the read-back leave it */
    c = once_begin();
    barrier(c, s_ms, VK_IMAGE_ASPECT_COLOR_BIT, VK_IMAGE_LAYOUT_UNDEFINED, VK_IMAGE_LAYOUT_COLOR_ATTACHMENT_OPTIMAL,
            0, VK_ACCESS_COLOR_ATTACHMENT_WRITE_BIT, VK_PIPELINE_STAGE_TOP_OF_PIPE_BIT,
            VK_PIPELINE_STAGE_COLOR_ATTACHMENT_OUTPUT_BIT);
    barrier(c, s_color, VK_IMAGE_ASPECT_COLOR_BIT, VK_IMAGE_LAYOUT_UNDEFINED, VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL,
            0, VK_ACCESS_SHADER_READ_BIT, VK_PIPELINE_STAGE_TOP_OF_PIPE_BIT, VK_PIPELINE_STAGE_FRAGMENT_SHADER_BIT);
    once_end(c);
    at[0] = s_ms_view;
    at[1] = s_dep_view;
    at[2] = s_color_view;
    fi.renderPass = s_pass[0];
    fi.attachmentCount = 3;
    fi.pAttachments = at;
    fi.width = (uint32_t)w;
    fi.height = (uint32_t)h;
    fi.layers = 1;
    if (!VK_OK(vkCreateFramebuffer(s_dev, &fi, NULL, &s_fb)))
        return 0;
    s_tw = w;
    s_th = h;
    di.sampler = s_linear;
    di.imageView = s_color_view;
    di.imageLayout = VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL;
    wr.dstSet = s_set_blit;
    wr.descriptorCount = 1;
    wr.descriptorType = VK_DESCRIPTOR_TYPE_COMBINED_IMAGE_SAMPLER;
    wr.pImageInfo = &di;
    vkUpdateDescriptorSets(s_dev, 1, &wr, 0, NULL);
    return 1;
}

/* ---- the passes ----------------------------------------------------------------------------- */
static int make_passes(void)
{
    VkAttachmentDescription a[3];
    VkAttachmentReference cr = { 0, VK_IMAGE_LAYOUT_COLOR_ATTACHMENT_OPTIMAL };
    VkAttachmentReference dr = { 1, VK_IMAGE_LAYOUT_DEPTH_STENCIL_ATTACHMENT_OPTIMAL };
    VkAttachmentReference rr = { 2, VK_IMAGE_LAYOUT_COLOR_ATTACHMENT_OPTIMAL };
    VkSubpassDescription sp;
    VkSubpassDependency dep[2];
    VkRenderPassCreateInfo rp = { VK_STRUCTURE_TYPE_RENDER_PASS_CREATE_INFO };
    int k;
    memset(a, 0, sizeof a);
    a[0].format = FMT;
    a[0].samples = SAMPLES;
    /* a frame may take more than one pass */
    a[0].storeOp = ONE_PASS ? VK_ATTACHMENT_STORE_OP_DONT_CARE : VK_ATTACHMENT_STORE_OP_STORE;
    a[0].stencilLoadOp = VK_ATTACHMENT_LOAD_OP_DONT_CARE;
    a[0].stencilStoreOp = VK_ATTACHMENT_STORE_OP_DONT_CARE;
    a[0].initialLayout = VK_IMAGE_LAYOUT_COLOR_ATTACHMENT_OPTIMAL;
    a[0].finalLayout = VK_IMAGE_LAYOUT_COLOR_ATTACHMENT_OPTIMAL;
    a[1].format = s_dep_fmt;
    a[1].samples = SAMPLES;
    a[1].loadOp = VK_ATTACHMENT_LOAD_OP_CLEAR;
    a[1].storeOp = VK_ATTACHMENT_STORE_OP_DONT_CARE;
    a[1].stencilLoadOp = VK_ATTACHMENT_LOAD_OP_DONT_CARE;
    a[1].stencilStoreOp = VK_ATTACHMENT_STORE_OP_DONT_CARE;
    a[1].initialLayout = VK_IMAGE_LAYOUT_UNDEFINED;
    a[1].finalLayout = VK_IMAGE_LAYOUT_DEPTH_STENCIL_ATTACHMENT_OPTIMAL;
    a[2].format = FMT;
    a[2].samples = VK_SAMPLE_COUNT_1_BIT;
    a[2].loadOp = VK_ATTACHMENT_LOAD_OP_DONT_CARE;
    a[2].storeOp = VK_ATTACHMENT_STORE_OP_STORE;
    a[2].stencilLoadOp = VK_ATTACHMENT_LOAD_OP_DONT_CARE;
    a[2].stencilStoreOp = VK_ATTACHMENT_STORE_OP_DONT_CARE;
    a[2].initialLayout = VK_IMAGE_LAYOUT_UNDEFINED;
    a[2].finalLayout = VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL;
    memset(&sp, 0, sizeof sp);
    sp.pipelineBindPoint = VK_PIPELINE_BIND_POINT_GRAPHICS;
    sp.colorAttachmentCount = 1;
    sp.pColorAttachments = &cr;
    sp.pResolveAttachments = &rr;
    sp.pDepthStencilAttachment = &dr;
    memset(dep, 0, sizeof dep);
    dep[0].srcSubpass = VK_SUBPASS_EXTERNAL;
    dep[0].dstSubpass = 0;
    dep[0].srcStageMask = VK_PIPELINE_STAGE_COLOR_ATTACHMENT_OUTPUT_BIT | VK_PIPELINE_STAGE_FRAGMENT_SHADER_BIT |
                          VK_PIPELINE_STAGE_TRANSFER_BIT | VK_PIPELINE_STAGE_LATE_FRAGMENT_TESTS_BIT;
    dep[0].dstStageMask = VK_PIPELINE_STAGE_COLOR_ATTACHMENT_OUTPUT_BIT | VK_PIPELINE_STAGE_EARLY_FRAGMENT_TESTS_BIT;
    dep[0].srcAccessMask = VK_ACCESS_COLOR_ATTACHMENT_WRITE_BIT | VK_ACCESS_SHADER_READ_BIT |
                           VK_ACCESS_TRANSFER_READ_BIT | VK_ACCESS_DEPTH_STENCIL_ATTACHMENT_WRITE_BIT;
    dep[0].dstAccessMask = VK_ACCESS_COLOR_ATTACHMENT_READ_BIT | VK_ACCESS_COLOR_ATTACHMENT_WRITE_BIT |
                           VK_ACCESS_DEPTH_STENCIL_ATTACHMENT_READ_BIT | VK_ACCESS_DEPTH_STENCIL_ATTACHMENT_WRITE_BIT;
    dep[1].srcSubpass = 0;
    dep[1].dstSubpass = VK_SUBPASS_EXTERNAL;
    dep[1].srcStageMask = VK_PIPELINE_STAGE_COLOR_ATTACHMENT_OUTPUT_BIT;
    dep[1].dstStageMask = VK_PIPELINE_STAGE_FRAGMENT_SHADER_BIT | VK_PIPELINE_STAGE_TRANSFER_BIT;
    dep[1].srcAccessMask = VK_ACCESS_COLOR_ATTACHMENT_WRITE_BIT;
    dep[1].dstAccessMask = VK_ACCESS_SHADER_READ_BIT | VK_ACCESS_TRANSFER_READ_BIT;
    rp.attachmentCount = 3;
    rp.pAttachments = a;
    rp.subpassCount = 1;
    rp.pSubpasses = &sp;
    rp.dependencyCount = 2;
    rp.pDependencies = dep;
    for (k = 0; k < 2; k++) {
        a[0].loadOp = k ? VK_ATTACHMENT_LOAD_OP_LOAD : VK_ATTACHMENT_LOAD_OP_CLEAR;
        if (!VK_OK(vkCreateRenderPass(s_dev, &rp, NULL, &s_pass[k])))
            return 0;
    }
    return 1;
}

/* the window's pass: the frame scaled into a swapchain image */
static int make_blit_pass(VkFormat fmt)
{
    VkAttachmentDescription a;
    VkAttachmentReference cr = { 0, VK_IMAGE_LAYOUT_COLOR_ATTACHMENT_OPTIMAL };
    VkSubpassDescription sp;
    VkSubpassDependency dep;
    VkRenderPassCreateInfo rp = { VK_STRUCTURE_TYPE_RENDER_PASS_CREATE_INFO };
    if (s_blit_pass && s_blit_fmt == fmt)
        return 1;
    if (s_blit_pass) {
        vkDestroyPipeline(s_dev, s_blit, NULL);
        vkDestroyRenderPass(s_dev, s_blit_pass, NULL);
        s_blit = VK_NULL_HANDLE;
    }
    memset(&a, 0, sizeof a);
    a.format = fmt;
    a.samples = VK_SAMPLE_COUNT_1_BIT;
    a.loadOp = VK_ATTACHMENT_LOAD_OP_CLEAR;
    a.storeOp = VK_ATTACHMENT_STORE_OP_STORE;
    a.stencilLoadOp = VK_ATTACHMENT_LOAD_OP_DONT_CARE;
    a.stencilStoreOp = VK_ATTACHMENT_STORE_OP_DONT_CARE;
    a.initialLayout = VK_IMAGE_LAYOUT_UNDEFINED;
    a.finalLayout = VK_IMAGE_LAYOUT_PRESENT_SRC_KHR;
    memset(&sp, 0, sizeof sp);
    sp.pipelineBindPoint = VK_PIPELINE_BIND_POINT_GRAPHICS;
    sp.colorAttachmentCount = 1;
    sp.pColorAttachments = &cr;
    memset(&dep, 0, sizeof dep);
    dep.srcSubpass = VK_SUBPASS_EXTERNAL;
    dep.dstSubpass = 0;
    dep.srcStageMask = VK_PIPELINE_STAGE_COLOR_ATTACHMENT_OUTPUT_BIT;
    dep.dstStageMask = VK_PIPELINE_STAGE_COLOR_ATTACHMENT_OUTPUT_BIT;
    dep.dstAccessMask = VK_ACCESS_COLOR_ATTACHMENT_WRITE_BIT;
    rp.attachmentCount = 1;
    rp.pAttachments = &a;
    rp.subpassCount = 1;
    rp.pSubpasses = &sp;
    rp.dependencyCount = 1;
    rp.pDependencies = &dep;
    s_blit_fmt = fmt;
    return VK_OK(vkCreateRenderPass(s_dev, &rp, NULL, &s_blit_pass));
}

/* ---- pipelines ----------------------------------------------------------------------------- */
static VkPipeline make_pipe(VkRenderPass pass, VkPipelineLayout lay, VkShaderModule vs, VkShaderModule fs,
                            int with_vertices, VkSampleCountFlagBits samples, int blend, int a2c,
                            int test, int write, int decal, int depth)
{
    VkPipelineShaderStageCreateInfo st[2];
    VkVertexInputBindingDescription vb;
    VkVertexInputAttributeDescription va[3];
    VkPipelineVertexInputStateCreateInfo vi = { VK_STRUCTURE_TYPE_PIPELINE_VERTEX_INPUT_STATE_CREATE_INFO };
    VkPipelineInputAssemblyStateCreateInfo ia = { VK_STRUCTURE_TYPE_PIPELINE_INPUT_ASSEMBLY_STATE_CREATE_INFO };
    VkPipelineViewportStateCreateInfo vp = { VK_STRUCTURE_TYPE_PIPELINE_VIEWPORT_STATE_CREATE_INFO };
    VkPipelineRasterizationStateCreateInfo rs = { VK_STRUCTURE_TYPE_PIPELINE_RASTERIZATION_STATE_CREATE_INFO };
    VkPipelineMultisampleStateCreateInfo ms = { VK_STRUCTURE_TYPE_PIPELINE_MULTISAMPLE_STATE_CREATE_INFO };
    VkPipelineDepthStencilStateCreateInfo ds = { VK_STRUCTURE_TYPE_PIPELINE_DEPTH_STENCIL_STATE_CREATE_INFO };
    VkPipelineColorBlendAttachmentState ba;
    VkPipelineColorBlendStateCreateInfo cb = { VK_STRUCTURE_TYPE_PIPELINE_COLOR_BLEND_STATE_CREATE_INFO };
    VkDynamicState dyn[2] = { VK_DYNAMIC_STATE_VIEWPORT, VK_DYNAMIC_STATE_SCISSOR };
    VkPipelineDynamicStateCreateInfo dy = { VK_STRUCTURE_TYPE_PIPELINE_DYNAMIC_STATE_CREATE_INFO };
    VkGraphicsPipelineCreateInfo pi = { VK_STRUCTURE_TYPE_GRAPHICS_PIPELINE_CREATE_INFO };
    VkPipeline p = VK_NULL_HANDLE;

    memset(st, 0, sizeof st);
    st[0].sType = st[1].sType = VK_STRUCTURE_TYPE_PIPELINE_SHADER_STAGE_CREATE_INFO;
    st[0].stage = VK_SHADER_STAGE_VERTEX_BIT;
    st[0].module = vs;
    st[0].pName = "main";
    st[1].stage = VK_SHADER_STAGE_FRAGMENT_BIT;
    st[1].module = fs;
    st[1].pName = "main";
    if (with_vertices) {
        vb.binding = 0;
        vb.stride = sizeof(RdrVtx);
        vb.inputRate = VK_VERTEX_INPUT_RATE_VERTEX;
        va[0].location = 0; va[0].binding = 0; va[0].format = VK_FORMAT_R32G32B32A32_SFLOAT; va[0].offset = offsetof(RdrVtx, x);
        va[1].location = 1; va[1].binding = 0; va[1].format = VK_FORMAT_R32G32_SFLOAT;       va[1].offset = offsetof(RdrVtx, s);
        va[2].location = 2; va[2].binding = 0; va[2].format = VK_FORMAT_R32G32B32A32_SFLOAT; va[2].offset = offsetof(RdrVtx, r);
        vi.vertexBindingDescriptionCount = 1;
        vi.pVertexBindingDescriptions = &vb;
        vi.vertexAttributeDescriptionCount = 3;
        vi.pVertexAttributeDescriptions = va;
    }
    ia.topology = with_vertices ? VK_PRIMITIVE_TOPOLOGY_TRIANGLE_LIST : VK_PRIMITIVE_TOPOLOGY_TRIANGLE_STRIP;
    vp.viewportCount = 1;
    vp.scissorCount = 1;
    rs.polygonMode = VK_POLYGON_MODE_FILL;
    rs.cullMode = VK_CULL_MODE_NONE;                  /* the drawer culls */
    rs.frontFace = VK_FRONT_FACE_COUNTER_CLOCKWISE;
    rs.lineWidth = 1.0f;
    rs.depthClampEnable = depth && s_depth_clamp ? VK_TRUE : VK_FALSE;   /* (the drawer has clipped) */
    ms.rasterizationSamples = samples;
    ms.alphaToCoverageEnable = a2c ? VK_TRUE : VK_FALSE;
    ds.depthTestEnable = depth ? VK_TRUE : VK_FALSE;
    ds.depthWriteEnable = depth && write ? VK_TRUE : VK_FALSE;
    ds.depthCompareOp = !test ? VK_COMPARE_OP_ALWAYS : decal ? VK_COMPARE_OP_LESS_OR_EQUAL : VK_COMPARE_OP_LESS;
    memset(&ba, 0, sizeof ba);
    ba.colorWriteMask = blend == RDR_BLEND_MEM ? 0 : (VK_COLOR_COMPONENT_R_BIT | VK_COLOR_COMPONENT_G_BIT |
                                                      VK_COLOR_COMPONENT_B_BIT | VK_COLOR_COMPONENT_A_BIT);
    if (blend == RDR_BLEND_ALPHA || blend == RDR_BLEND_ADD) {
        ba.blendEnable = VK_TRUE;
        ba.srcColorBlendFactor = VK_BLEND_FACTOR_SRC_ALPHA;
        ba.dstColorBlendFactor = blend == RDR_BLEND_ADD ? VK_BLEND_FACTOR_ONE : VK_BLEND_FACTOR_ONE_MINUS_SRC_ALPHA;
        ba.colorBlendOp = VK_BLEND_OP_ADD;
        ba.srcAlphaBlendFactor = VK_BLEND_FACTOR_ZERO;
        ba.dstAlphaBlendFactor = VK_BLEND_FACTOR_ONE;
        ba.alphaBlendOp = VK_BLEND_OP_ADD;
    }
    cb.attachmentCount = 1;
    cb.pAttachments = &ba;
    dy.dynamicStateCount = 2;
    dy.pDynamicStates = dyn;
    pi.stageCount = 2;
    pi.pStages = st;
    pi.pVertexInputState = &vi;
    pi.pInputAssemblyState = &ia;
    pi.pViewportState = &vp;
    pi.pRasterizationState = &rs;
    pi.pMultisampleState = &ms;
    pi.pDepthStencilState = &ds;
    pi.pColorBlendState = &cb;
    pi.pDynamicState = &dy;
    pi.layout = lay;
    pi.renderPass = pass;
    if (!VK_OK(vkCreateGraphicsPipelines(s_dev, VK_NULL_HANDLE, 1, &pi, NULL, &p)))
        return VK_NULL_HANDLE;
    return p;
}

static VkPipeline pipe_for(int b, int test, int write, int decal)
{
    VkPipeline *p = &s_pipes[b][test][write][decal];
    if (!*p)
        *p = make_pipe(s_pass[0], s_playout, s_vs, s_fs, 1, SAMPLES, b == 4 ? RDR_BLEND_OPAQUE : b, b == 4,
                       test, write, decal, 1);
    return *p;
}

#if defined(__ANDROID__)
/* The combinations the title and a race begin with, made at the start: a phone takes its time over
 * each, and in the game several would fall into one picture */
static void pipes_ahead(void)
{
    static const uint8_t k_first[][4] = {             /* [blend][test][write][decal], as s_pipes */
        { 0, 0, 0, 0 }, { 0, 1, 1, 0 }, { 1, 0, 0, 0 }, { 1, 1, 0, 0 }, { 1, 1, 0, 1 }, { 1, 1, 1, 0 }, { 4, 1, 1, 0 },
    };
    size_t i;
    for (i = 0; i < sizeof k_first / sizeof k_first[0]; i++)
        pipe_for(k_first[i][0], k_first[i][1], k_first[i][2], k_first[i][3]);
}
#endif

/* ---- start-up ----------------------------------------------------------------------------- */
static int has_ext(const VkExtensionProperties *e, uint32_t n, const char *name)
{
    uint32_t i;
    for (i = 0; i < n; i++)
        if (!strcmp(e[i].extensionName, name))
            return 1;
    return 0;
}

static int make_instance(void)
{
    VkApplicationInfo app = { VK_STRUCTURE_TYPE_APPLICATION_INFO };
    VkInstanceCreateInfo ci = { VK_STRUCTURE_TYPE_INSTANCE_CREATE_INFO };
    VkExtensionProperties ext[64];
    uint32_t n = 64;
    const char *want[8];
    uint32_t nw = 0;
#if defined(__linux__)
    if (!functions_find())
        return 0;
#endif
    vkEnumerateInstanceExtensionProperties(NULL, &n, ext);
#if defined(__APPLE__)
    if (has_ext(ext, n, VK_KHR_SURFACE_EXTENSION_NAME) && has_ext(ext, n, VK_EXT_METAL_SURFACE_EXTENSION_NAME)) {
        want[nw++] = VK_KHR_SURFACE_EXTENSION_NAME;
        want[nw++] = VK_EXT_METAL_SURFACE_EXTENSION_NAME;
    }
#elif defined(_WIN32)
    if (has_ext(ext, n, VK_KHR_SURFACE_EXTENSION_NAME) && has_ext(ext, n, SBK_KHR_WIN32_SURFACE_EXTENSION_NAME)) {
        want[nw++] = VK_KHR_SURFACE_EXTENSION_NAME;
        want[nw++] = SBK_KHR_WIN32_SURFACE_EXTENSION_NAME;
    }
#elif defined(__ANDROID__)
    if (has_ext(ext, n, VK_KHR_SURFACE_EXTENSION_NAME) && has_ext(ext, n, VK_KHR_ANDROID_SURFACE_EXTENSION_NAME)) {
        want[nw++] = VK_KHR_SURFACE_EXTENSION_NAME;
        want[nw++] = VK_KHR_ANDROID_SURFACE_EXTENSION_NAME;
    }
#elif defined(__linux__)
    {
        const char *const *hx;
        uint32_t nh = 0, i, all = 1;
        if (host_linux_vk_extensions(&hx, &nh) && nh <= 4) {
            for (i = 0; i < nh; i++)
                all &= (uint32_t)has_ext(ext, n, hx[i]);
            for (i = 0; all && i < nh; i++)
                want[nw++] = hx[i];
        }
    }
#endif
#ifdef VK_KHR_portability_enumeration       /* (headers before 1.3.208 have it not: Ubuntu 22.04's) */
    if (has_ext(ext, n, VK_KHR_PORTABILITY_ENUMERATION_EXTENSION_NAME)) {   /* MoltenVK is listed only if asked */
        want[nw++] = VK_KHR_PORTABILITY_ENUMERATION_EXTENSION_NAME;
        ci.flags |= VK_INSTANCE_CREATE_ENUMERATE_PORTABILITY_BIT_KHR;
        if (has_ext(ext, n, VK_KHR_GET_PHYSICAL_DEVICE_PROPERTIES_2_EXTENSION_NAME))
            want[nw++] = VK_KHR_GET_PHYSICAL_DEVICE_PROPERTIES_2_EXTENSION_NAME;   /* its device side needs it */
    }
#endif
    app.pApplicationName = "Snowboard Kids 2";
    app.apiVersion = VK_API_VERSION_1_0;
    ci.pApplicationInfo = &app;
    ci.enabledExtensionCount = nw;
    ci.ppEnabledExtensionNames = want;
    return VK_OK(vkCreateInstance(&ci, NULL, &s_inst));
}

static int make_surface(void)
{
    if (!s_window)
        return 0;
#if defined(__APPLE__)
    {
        VkMetalSurfaceCreateInfoEXT si = { VK_STRUCTURE_TYPE_METAL_SURFACE_CREATE_INFO_EXT };
        si.pLayer = s_window;
        return vkCreateMetalSurfaceEXT(s_inst, &si, NULL, &s_surface) == VK_SUCCESS;
    }
#elif defined(_WIN32)
    {
        sbk_win32_surface_info si;
        sbk_create_win32_surface fn =
            (sbk_create_win32_surface)vkGetInstanceProcAddr(s_inst, "vkCreateWin32SurfaceKHR");
        memset(&si, 0, sizeof si);
        si.sType = SBK_STRUCTURE_TYPE_WIN32_SURFACE_CREATE_INFO_KHR;
        si.hinstance = GetModuleHandleA(NULL);
        si.hwnd = s_window;
        return fn && fn(s_inst, &si, NULL, &s_surface) == VK_SUCCESS;
    }
#elif defined(__ANDROID__)
    {
        /* the window there is now: this is the pictures' thread, and the host takes no window
         * away while that draws (sbk_phone_rests) */
        VkAndroidSurfaceCreateInfoKHR si = { VK_STRUCTURE_TYPE_ANDROID_SURFACE_CREATE_INFO_KHR };
        si.window = (struct ANativeWindow *)host_window_handle();
        return si.window && VK_OK(vkCreateAndroidSurfaceKHR(s_inst, &si, NULL, &s_surface));
    }
#elif defined(__linux__)
    return host_linux_vk_surface(s_window, s_inst, &s_surface);
#else
    return 0;
#endif
}

static int make_device(void)
{
    VkPhysicalDevice devs[8];
    uint32_t nd = 8, i, j;
    float prio = 1.0f;
    VkDeviceQueueCreateInfo qi = { VK_STRUCTURE_TYPE_DEVICE_QUEUE_CREATE_INFO };
    VkDeviceCreateInfo ci = { VK_STRUCTURE_TYPE_DEVICE_CREATE_INFO };
    VkPhysicalDeviceFeatures have, on;
    VkExtensionProperties ext[256];
    uint32_t ne = 256;
    const char *want[2];
    uint32_t nw = 0;
    VkPhysicalDeviceProperties pr;
    static const VkFormat deps[] = { VK_FORMAT_D32_SFLOAT, VK_FORMAT_D24_UNORM_S8_UINT, VK_FORMAT_D32_SFLOAT_S8_UINT };

    if (!VK_OK(vkEnumeratePhysicalDevices(s_inst, &nd, devs)) || nd == 0)
        return 0;
    s_phys = VK_NULL_HANDLE;
    for (i = 0; i < nd && !s_phys; i++) {            /* a queue that draws, and presents to the window */
        VkQueueFamilyProperties qf[16];
        uint32_t nq = 16;
        vkGetPhysicalDeviceQueueFamilyProperties(devs[i], &nq, qf);
        for (j = 0; j < nq; j++) {
            VkBool32 pres = VK_TRUE;
            if (s_surface)
                vkGetPhysicalDeviceSurfaceSupportKHR(devs[i], j, s_surface, &pres);
            if ((qf[j].queueFlags & VK_QUEUE_GRAPHICS_BIT) && pres) {
                s_phys = devs[i];
                s_qfam = j;
                break;
            }
        }
    }
    if (!s_phys)
        return 0;
    vkGetPhysicalDeviceProperties(s_phys, &pr);
    vkGetPhysicalDeviceMemoryProperties(s_phys, &s_memprops);
    vkGetPhysicalDeviceFeatures(s_phys, &have);
    s_ubo_align = pr.limits.minUniformBufferOffsetAlignment < 16 ? 16 : pr.limits.minUniformBufferOffsetAlignment;
    if (!(pr.limits.framebufferColorSampleCounts & SAMPLES) || !(pr.limits.framebufferDepthSampleCounts & SAMPLES)) {
        fprintf(stderr, "rdr_vulkan: %s cannot multisample 4x\n", pr.deviceName);
        return 0;
    }
    for (i = 0; i < sizeof deps / sizeof deps[0]; i++) {
        VkFormatProperties fp;
        vkGetPhysicalDeviceFormatProperties(s_phys, deps[i], &fp);
        if (fp.optimalTilingFeatures & VK_FORMAT_FEATURE_DEPTH_STENCIL_ATTACHMENT_BIT) {
            s_dep_fmt = deps[i];
            break;
        }
    }
    if (!s_dep_fmt)
        return 0;
    vkEnumerateDeviceExtensionProperties(s_phys, NULL, &ne, ext);
    if (has_ext(ext, ne, VK_KHR_SWAPCHAIN_EXTENSION_NAME))
        want[nw++] = VK_KHR_SWAPCHAIN_EXTENSION_NAME;
    if (has_ext(ext, ne, "VK_KHR_portability_subset"))
        want[nw++] = "VK_KHR_portability_subset";
    memset(&on, 0, sizeof on);
    on.depthClamp = s_depth_clamp = have.depthClamp ? VK_TRUE : VK_FALSE;
    qi.queueFamilyIndex = s_qfam;
    qi.queueCount = 1;
    qi.pQueuePriorities = &prio;
    ci.queueCreateInfoCount = 1;
    ci.pQueueCreateInfos = &qi;
    ci.enabledExtensionCount = nw;
    ci.ppEnabledExtensionNames = want;
    ci.pEnabledFeatures = &on;
    if (!VK_OK(vkCreateDevice(s_phys, &ci, NULL, &s_dev)))
        return 0;
    vkGetDeviceQueue(s_dev, s_qfam, 0, &s_queue);
    fprintf(stderr, "rdr: vulkan on %s\n", pr.deviceName);
    return 1;
}

static int make_layouts(void)
{
    VkDescriptorSetLayoutBinding b;
    VkDescriptorSetLayoutCreateInfo li = { VK_STRUCTURE_TYPE_DESCRIPTOR_SET_LAYOUT_CREATE_INFO };
    VkDescriptorSetLayout lays[2];
    VkPipelineLayoutCreateInfo pl = { VK_STRUCTURE_TYPE_PIPELINE_LAYOUT_CREATE_INFO };
    VkPushConstantRange pc;
    VkDescriptorPoolSize ps[2];
    VkDescriptorPoolCreateInfo pi = { VK_STRUCTURE_TYPE_DESCRIPTOR_POOL_CREATE_INFO };
    VkDescriptorSetAllocateInfo da = { VK_STRUCTURE_TYPE_DESCRIPTOR_SET_ALLOCATE_INFO };
    VkDescriptorBufferInfo bi;
    int f;
    VkWriteDescriptorSet wr = { VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET };
    VkSamplerCreateInfo si = { VK_STRUCTURE_TYPE_SAMPLER_CREATE_INFO };
    VkShaderModuleCreateInfo mi = { VK_STRUCTURE_TYPE_SHADER_MODULE_CREATE_INFO };

    memset(&b, 0, sizeof b);
    li.bindingCount = 1;
    li.pBindings = &b;
    b.binding = 0;
    b.descriptorCount = 1;
    b.descriptorType = VK_DESCRIPTOR_TYPE_UNIFORM_BUFFER_DYNAMIC;
    b.stageFlags = VK_SHADER_STAGE_VERTEX_BIT | VK_SHADER_STAGE_FRAGMENT_BIT;
    if (!VK_OK(vkCreateDescriptorSetLayout(s_dev, &li, NULL, &s_lay_ubo)))
        return 0;
    b.descriptorCount = NTEX;
    b.descriptorType = VK_DESCRIPTOR_TYPE_COMBINED_IMAGE_SAMPLER;
    b.stageFlags = VK_SHADER_STAGE_FRAGMENT_BIT;
    if (!VK_OK(vkCreateDescriptorSetLayout(s_dev, &li, NULL, &s_lay_tex)))
        return 0;
    b.descriptorCount = 1;
    if (!VK_OK(vkCreateDescriptorSetLayout(s_dev, &li, NULL, &s_lay_blit)))
        return 0;
    lays[0] = s_lay_ubo;
    lays[1] = s_lay_tex;
    pl.setLayoutCount = 2;
    pl.pSetLayouts = lays;
    if (!VK_OK(vkCreatePipelineLayout(s_dev, &pl, NULL, &s_playout)))
        return 0;
    pc.stageFlags = VK_SHADER_STAGE_VERTEX_BIT;
    pc.offset = 0;
    pc.size = 16;                                     /* vec4 r */
    pl.setLayoutCount = 1;
    pl.pSetLayouts = &s_lay_blit;
    pl.pushConstantRangeCount = 1;
    pl.pPushConstantRanges = &pc;
    if (!VK_OK(vkCreatePipelineLayout(s_dev, &pl, NULL, &s_blit_layout)))
        return 0;

    ps[0].type = VK_DESCRIPTOR_TYPE_UNIFORM_BUFFER_DYNAMIC;
    ps[0].descriptorCount = FRAMES;
    ps[1].type = VK_DESCRIPTOR_TYPE_COMBINED_IMAGE_SAMPLER;
    ps[1].descriptorCount = 2;                        /* the frame, the blur */
    pi.maxSets = FRAMES + 2;
    pi.poolSizeCount = 2;
    pi.pPoolSizes = ps;
    if (!VK_OK(vkCreateDescriptorPool(s_dev, &pi, NULL, &s_pool_fixed)))
        return 0;
    ps[0].type = VK_DESCRIPTOR_TYPE_COMBINED_IMAGE_SAMPLER;
    ps[0].descriptorCount = MAX_SETS * NTEX;
    pi.maxSets = MAX_SETS;
    pi.poolSizeCount = 1;
    for (f = 0; f < FRAMES; f++)
        if (!VK_OK(vkCreateDescriptorPool(s_dev, &pi, NULL, &s_f[f].pool)))
            return 0;

    da.descriptorPool = s_pool_fixed;
    da.descriptorSetCount = 1;
    bi.offset = 0;
    bi.range = sizeof(U);
    wr.descriptorCount = 1;
    wr.descriptorType = VK_DESCRIPTOR_TYPE_UNIFORM_BUFFER_DYNAMIC;
    wr.pBufferInfo = &bi;
    da.pSetLayouts = &s_lay_ubo;
    for (f = 0; f < FRAMES; f++) {
        if (!VK_OK(vkAllocateDescriptorSets(s_dev, &da, &s_f[f].set_ubo)))
            return 0;
        bi.buffer = s_f[f].ubo.buf;
        wr.dstSet = s_f[f].set_ubo;
        vkUpdateDescriptorSets(s_dev, 1, &wr, 0, NULL);
    }
    da.pSetLayouts = &s_lay_blit;
    if (!VK_OK(vkAllocateDescriptorSets(s_dev, &da, &s_set_blit)) ||
        !VK_OK(vkAllocateDescriptorSets(s_dev, &da, &s_set_blur)))
        return 0;

    si.magFilter = si.minFilter = VK_FILTER_NEAREST;   /* (texels are fetched, not sampled) */
    si.mipmapMode = VK_SAMPLER_MIPMAP_MODE_NEAREST;
    si.addressModeU = si.addressModeV = si.addressModeW = VK_SAMPLER_ADDRESS_MODE_CLAMP_TO_EDGE;
    if (!VK_OK(vkCreateSampler(s_dev, &si, NULL, &s_nearest)))
        return 0;
    si.magFilter = si.minFilter = VK_FILTER_LINEAR;    /* the frame into the window */
    if (!VK_OK(vkCreateSampler(s_dev, &si, NULL, &s_linear)))
        return 0;

#define MODULE(var, code) mi.codeSize = sizeof code; mi.pCode = code; \
    if (!VK_OK(vkCreateShaderModule(s_dev, &mi, NULL, &var))) return 0;
    MODULE(s_vs, k_draw_vert)
    MODULE(s_fs, k_draw_frag)
#if defined(__ANDROID__)
    MODULE(s_bvs, k_blit_turned_vert)
#else
    MODULE(s_bvs, k_blit_vert)
#endif
    MODULE(s_bfs, k_blit_frag)
#undef MODULE
    return 1;
}

static int start(void)
{
    VkCommandPoolCreateInfo pi = { VK_STRUCTURE_TYPE_COMMAND_POOL_CREATE_INFO };
    VkCommandBufferAllocateInfo ai = { VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO };
    VkFenceCreateInfo fi = { VK_STRUCTURE_TYPE_FENCE_CREATE_INFO };
    VkSemaphoreCreateInfo si = { VK_STRUCTURE_TYPE_SEMAPHORE_CREATE_INFO };
    static const uint8_t none[4] = { 0, 0, 0, 0 };
    int f;
    if (!make_instance())
        return 0;
    if (!make_surface())
        s_surface = VK_NULL_HANDLE;
    if (!make_device())
        return 0;
    pi.flags = VK_COMMAND_POOL_CREATE_RESET_COMMAND_BUFFER_BIT;
    pi.queueFamilyIndex = s_qfam;
    ai.level = VK_COMMAND_BUFFER_LEVEL_PRIMARY;
    ai.commandBufferCount = 1;
    if (!VK_OK(vkCreateCommandPool(s_dev, &pi, NULL, &s_pool)))
        return 0;
    ai.commandPool = s_pool;
    for (f = 0; f < FRAMES; f++) {
        vframe *fr = &s_f[f];
        if (!VK_OK(vkAllocateCommandBuffers(s_dev, &ai, &fr->cmd)) ||
            !VK_OK(vkAllocateCommandBuffers(s_dev, &ai, &fr->upcmd)) ||
            !VK_OK(vkCreateFence(s_dev, &fi, NULL, &fr->fence)) ||
            !VK_OK(vkCreateSemaphore(s_dev, &si, NULL, &fr->acquire)) ||
            !make_ring(&fr->ubo, VK_BUFFER_USAGE_UNIFORM_BUFFER_BIT) ||
            !make_ring(&fr->vtx, VK_BUFFER_USAGE_VERTEX_BUFFER_BIT))
            return 0;
    }
    if (!make_layouts() || !make_passes())
        return 0;
#if defined(__ANDROID__)
    pipes_ahead();
#endif
    s_captex = 256;
    s_tex = (vtex *)calloc((size_t)s_captex, sizeof *s_tex);
    s_ntex = 1;
    return tex_make(&s_tex[0], none, 1, 1);           /* handle 0: no texture, reads zero */
}

int rdr_init(void)
{
    if (start())
        return 1;
    fprintf(stderr, "rdr_vulkan: no Vulkan device\n");
#ifdef HOST_LINUX_VULKAN
    if (s_window)                                     /* nothing can be shown: say so, and end */
        host_linux_fail("Snowboard Kids 2 needs a graphics driver with Vulkan.");
#elif defined(__ANDROID__)
    host_android_fail("Snowboard Kids 2 needs a graphics driver with Vulkan.");
#endif
    return 0;
}

/* ---- the window ---------------------------------------------------------------------------- */
static void swap_destroy(void)
{
    uint32_t i;
    if (!s_swap)
        return;
    vkDeviceWaitIdle(s_dev);
    for (i = 0; i < s_nswap; i++) {
        vkDestroyFramebuffer(s_dev, s_swap_fb[i], NULL);
        vkDestroyImageView(s_dev, s_swap_view[i], NULL);
        vkDestroySemaphore(s_dev, s_sem_done[i], NULL);
    }
    free(s_sem_done);
    s_sem_done = NULL;
    vkDestroySwapchainKHR(s_dev, s_swap, NULL);
    s_swap = VK_NULL_HANDLE;
    free(s_swap_img);
    free(s_swap_view);
    free(s_swap_fb);
    s_swap_img = NULL;
    s_swap_view = NULL;
    s_swap_fb = NULL;
    s_nswap = 0;
}

#ifdef SBK_PHONE
/* the surface and all that was made for it let go; the next picture's makes another */
static void surface_drop(void)
{
    if (!s_dev || !s_surface)
        return;
    vkDeviceWaitIdle(s_dev);
    if (s_shows) {                                    /* an image was taken and not drawn on: its semaphore is set */
        VkSemaphoreCreateInfo si = { VK_STRUCTURE_TYPE_SEMAPHORE_CREATE_INFO };
        vkDestroySemaphore(s_dev, s_fr->acquire, NULL);
        VK_OK(vkCreateSemaphore(s_dev, &si, NULL, &s_fr->acquire));
        s_shows = 0;
    }
    swap_destroy();
    vkDestroySurfaceKHR(s_inst, s_surface, NULL);
    s_surface = VK_NULL_HANDLE;
}
#endif

#if defined(__ANDROID__)
/* what blit_turned.vert turns the frame with: a quarter, a half and three quarters clockwise */
static const float k_turns[4][4] = { { 1, 0, 0, 1 }, { 0, 1, -1, 0 }, { -1, 0, 0, -1 }, { 0, -1, 1, 0 } };

static int quarters(VkSurfaceTransformFlagBitsKHR t)
{
    return t == VK_SURFACE_TRANSFORM_ROTATE_90_BIT_KHR ? 1 : t == VK_SURFACE_TRANSFORM_ROTATE_180_BIT_KHR ? 2
           : t == VK_SURFACE_TRANSFORM_ROTATE_270_BIT_KHR ? 3 : 0;
}
#endif

/* the window's size in pixels (0 x 0 when minimised or there is none) */
static void window_size(uint32_t *w, uint32_t *h)
{
    VkSurfaceCapabilitiesKHR caps;
    *w = *h = 0;
    if (!s_surface || vkGetPhysicalDeviceSurfaceCapabilitiesKHR(s_phys, s_surface, &caps) != VK_SUCCESS)
        return;
#if defined(__ANDROID__)
    {                                                 /* (the surface's size follows the window's a picture later) */
        int fw = 0, fh = 0;
        host_window_pixels(&fw, &fh);
        *w = fw > 0 ? (uint32_t)fw : 0;
        *h = fh > 0 ? (uint32_t)fh : 0;
        s_turn_now = quarters(caps.currentTransform) ? caps.currentTransform : VK_SURFACE_TRANSFORM_IDENTITY_BIT_KHR;
        return;
    }
#endif
    if (caps.currentExtent.width == UINT32_MAX) {     /* the window says (Wayland): its pixels */
        int fw = 0, fh = 0;
        host_window_pixels(&fw, &fh);
        *w = fw > 0 ? (uint32_t)fw : (uint32_t)s_fb_w * 2;
        *h = fh > 0 ? (uint32_t)fh : (uint32_t)s_fb_h * 2;
        return;
    }
    *w = caps.currentExtent.width;
    *h = caps.currentExtent.height;
}

static int swap_make(void)
{
    VkSurfaceCapabilitiesKHR caps;
    VkSwapchainCreateInfoKHR ci = { VK_STRUCTURE_TYPE_SWAPCHAIN_CREATE_INFO_KHR };
    VkSurfaceFormatKHR fmts[32];
    uint32_t nf = 32, i;
    if (!s_surface || !VK_OK(vkGetPhysicalDeviceSurfaceCapabilitiesKHR(s_phys, s_surface, &caps)))
        return 0;
    window_size(&ci.imageExtent.width, &ci.imageExtent.height);
    if (!ci.imageExtent.width || !ci.imageExtent.height)
        return 0;                                     /* minimised */
    s_win_w = ci.imageExtent.width;
    s_win_h = ci.imageExtent.height;
#if defined(__ANDROID__)
    if (quarters(s_turn_now) & 1) {                   /* the image is upright, as the display is */
        ci.imageExtent.width = s_win_h;
        ci.imageExtent.height = s_win_w;
    }
#endif
    vkGetPhysicalDeviceSurfaceFormatsKHR(s_phys, s_surface, &nf, fmts);
    if (!nf)
        return 0;
    ci.imageFormat = fmts[0].format;
    ci.imageColorSpace = fmts[0].colorSpace;
    for (i = 0; i < nf; i++)
        if (fmts[i].format == VK_FORMAT_B8G8R8A8_UNORM || fmts[i].format == VK_FORMAT_R8G8B8A8_UNORM) {
            ci.imageFormat = fmts[i].format;
            ci.imageColorSpace = fmts[i].colorSpace;
            break;
        }
    /* one picture for each time the display shows one: its rate is the pictures' (gfx.c), and
     * the game's own time does not hang on it (os/thread.c) */
    ci.presentMode = VK_PRESENT_MODE_FIFO_KHR;
    ci.surface = s_surface;
    ci.minImageCount = caps.minImageCount + 1;
    if (caps.maxImageCount && ci.minImageCount > caps.maxImageCount)
        ci.minImageCount = caps.maxImageCount;
    ci.imageArrayLayers = 1;
    ci.imageUsage = VK_IMAGE_USAGE_COLOR_ATTACHMENT_BIT;
    ci.imageSharingMode = VK_SHARING_MODE_EXCLUSIVE;
    ci.preTransform = caps.currentTransform;
#if defined(__ANDROID__)
    ci.preTransform = s_turn = s_turn_now;
#endif
    ci.compositeAlpha = (caps.supportedCompositeAlpha & VK_COMPOSITE_ALPHA_OPAQUE_BIT_KHR)
                            ? VK_COMPOSITE_ALPHA_OPAQUE_BIT_KHR : (VkCompositeAlphaFlagBitsKHR)caps.supportedCompositeAlpha;
    ci.clipped = VK_TRUE;
    if (!make_blit_pass(ci.imageFormat) || !VK_OK(vkCreateSwapchainKHR(s_dev, &ci, NULL, &s_swap)))
        return 0;
    if (!s_blit && !(s_blit = make_pipe(s_blit_pass, s_blit_layout, s_bvs, s_bfs, 0, VK_SAMPLE_COUNT_1_BIT,
                                        RDR_BLEND_OPAQUE, 0, 0, 0, 0, 0)))
        return 0;
    s_swap_w = ci.imageExtent.width;
    s_swap_h = ci.imageExtent.height;
    vkGetSwapchainImagesKHR(s_dev, s_swap, &s_nswap, NULL);
    s_swap_img = (VkImage *)calloc(s_nswap, sizeof *s_swap_img);
    s_swap_view = (VkImageView *)calloc(s_nswap, sizeof *s_swap_view);
    s_swap_fb = (VkFramebuffer *)calloc(s_nswap, sizeof *s_swap_fb);
    s_sem_done = (VkSemaphore *)calloc(s_nswap, sizeof *s_sem_done);
    vkGetSwapchainImagesKHR(s_dev, s_swap, &s_nswap, s_swap_img);
    for (i = 0; i < s_nswap; i++) {
        VkFramebufferCreateInfo fi = { VK_STRUCTURE_TYPE_FRAMEBUFFER_CREATE_INFO };
        VkSemaphoreCreateInfo sci = { VK_STRUCTURE_TYPE_SEMAPHORE_CREATE_INFO };
        if (!VK_OK(vkCreateSemaphore(s_dev, &sci, NULL, &s_sem_done[i])))
            return 0;
        s_swap_view[i] = make_view(s_swap_img[i], ci.imageFormat, VK_IMAGE_ASPECT_COLOR_BIT);
        fi.renderPass = s_blit_pass;
        fi.attachmentCount = 1;
        fi.pAttachments = &s_swap_view[i];
        fi.width = s_swap_w;
        fi.height = s_swap_h;
        fi.layers = 1;
        if (!VK_OK(vkCreateFramebuffer(s_dev, &fi, NULL, &s_swap_fb[i])))
            return 0;
    }
    return 1;
}

/* ---- a frame ------------------------------------------------------------------------------- */
static void fence_wait(vframe *f)
{
    if (f->submitted) {
        vkWaitForFences(s_dev, 1, &f->fence, VK_TRUE, UINT64_MAX);
        f->submitted = 0;
    }
}

/* every frame submitted has finished */
static void frame_wait(void)
{
    int i;
    for (i = 0; i < FRAMES; i++)
        fence_wait(&s_f[i]);
}

/* the next frame to fill, once it is done with: the older of the two */
static void frame_open(void)
{
    if (!s_open) {
        s_fr = &s_f[(s_fr - s_f + 1) % FRAMES];
        fence_wait(s_fr);
        reap(s_fr);
        s_open = 1;
    }
    fence_wait(s_fr);
}

/* what the frame's command buffer has bound, and the draw being gathered
 * (count 0: none) */
static struct {
    VkPipeline pipe;
    VkDescriptorSet set;
    long uo;                                          /* the uniforms bound, -1: none */
    int sc[4], vtx;
    U u;                                              /* those last written to the ring */
    long ulast;                                       /* at this offset, -1: none yet */
} s_bound;

static struct {
    int mode, sc[4], tex[NTEX];
    U u;
    int first, count;                                 /* vertices in the frame's ring */
    RdrState st;                                      /* the state of the last draw added, */
    int depth;                                        /* and whether it tested depth */
} s_b;

static void pass_begin(int load_color)
{
    VkRenderPassBeginInfo rb = { VK_STRUCTURE_TYPE_RENDER_PASS_BEGIN_INFO };
    VkClearValue cv[3];
    VkViewport v;
    memset(cv, 0, sizeof cv);
    cv[0].color.float32[3] = 1.0f;
    cv[1].depthStencil.depth = 1.0f;
    rb.renderPass = s_pass[load_color ? 1 : 0];
    rb.framebuffer = s_fb;
    rb.renderArea.extent.width = (uint32_t)s_tw;
    rb.renderArea.extent.height = (uint32_t)s_th;
    rb.clearValueCount = 3;
    rb.pClearValues = cv;
    vkCmdBeginRenderPass(s_fr->cmd, &rb, VK_SUBPASS_CONTENTS_INLINE);
    v.x = v.y = 0;
    v.width = (float)s_tw;
    v.height = (float)s_th;
    v.minDepth = 0;
    v.maxDepth = 1;
    vkCmdSetViewport(s_fr->cmd, 0, 1, &v);
    s_in_pass = 1;
}

/* the window's next image, taken: with a queue of them that the display empties at its own
 * rate (FIFO), that is the wait */
#if defined(__ANDROID__)
/* not for ever: the system may stop showing the window, and then waits for this thread before it
 * says so (sbk_phone_rests). Before Android 11 no other time is understood */
#define ACQUIRE_NS (android_get_device_api_level() >= 30 ? 500000000ull : UINT64_MAX)
#else
#define ACQUIRE_NS UINT64_MAX
#endif

int rdr_wait(int *w, int *h)
{
    uint32_t ww, wh;
    int tries;
    *w = *h = 0;
#ifdef SBK_PHONE
    if (s_dev && !s_surface && make_surface()) {      /* the window is another one than before */
        VkBool32 pres = VK_FALSE;
        vkGetPhysicalDeviceSurfaceSupportKHR(s_phys, s_qfam, s_surface, &pres);
    }
#endif
    if (!s_dev || !s_surface)
        return 0;
    if (s_shows) {                                    /* (taken, and no picture drawn on it) */
        *w = (int)s_win_w;
        *h = (int)s_win_h;
        return 1;
    }
    frame_open();
    for (tries = 0; tries < 3 && !s_shows; tries++) {
        VkResult r;
        window_size(&ww, &wh);
        if (s_swap && (ww != s_win_w || wh != s_win_h))
            swap_destroy();
#if defined(__ANDROID__)
        if (s_swap && s_turn != s_turn_now)           /* the phone was turned round */
            swap_destroy();
#endif
        if (!ww || !wh || (!s_swap && !swap_make()))
            return 0;
        r = vkAcquireNextImageKHR(s_dev, s_swap, ACQUIRE_NS, s_fr->acquire, VK_NULL_HANDLE, &s_image);
        if (r == VK_SUCCESS || r == VK_SUBOPTIMAL_KHR)
            s_shows = 1;
        else if (r == VK_ERROR_OUT_OF_DATE_KHR)
            swap_destroy();
        else {
#ifdef SBK_PHONE
            if (r == VK_ERROR_SURFACE_LOST_KHR)
                surface_drop();
#endif
            return 0;
        }
    }
    *w = (int)s_win_w;
    *h = (int)s_win_h;
    return s_shows;
}

void rdr_frame_begin(float fb_w, float fb_h, int tw, int th)
{
    VkCommandBufferBeginInfo bi = { VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO };
    if (!s_dev)
        return;
    s_frames++;
    s_fb_w = fb_w;
    s_fb_h = fb_h;
    frame_open();
    s_fr->ubo.used = s_fr->vtx.used = 0;
    vkResetDescriptorPool(s_dev, s_fr->pool, 0);
    s_set_last = VK_NULL_HANDLE;
    memset(&s_bound, 0, sizeof s_bound);
    s_bound.uo = s_bound.ulast = -1;
    s_b.count = 0;
    if (!s_color || tw != s_tw || th != s_th)
        if (!targets_make(tw, th))
            return;
    s_sx = (float)s_tw / fb_w;
    s_sy = (float)s_th / fb_h;
    s_scale = s_sy;
    vkResetCommandBuffer(s_fr->cmd, 0);
    bi.flags = VK_COMMAND_BUFFER_USAGE_ONE_TIME_SUBMIT_BIT;
    vkBeginCommandBuffer(s_fr->cmd, &bi);
    s_recording = 1;
    pass_begin(0);
}

static void uniforms(const RdrState *st, U *u)
{
    int c, k;
    memset(u, 0, sizeof *u);
    for (c = 0; c < 2; c++)
        for (k = 0; k < 4; k++) {
            u->cc[c * 2][k] = st->cc.rgb[c][k];
            u->cc[c * 2 + 1][k] = st->cc.a[c][k];
        }
    memcpy(u->prim, st->prim, sizeof u->prim);
    memcpy(u->env, st->env, sizeof u->env);
    memcpy(u->fog, st->fog, sizeof u->fog);
    memcpy(u->blendc, st->blend, sizeof u->blendc);
    u->plod = st->prim_lod_frac;
    u->scale = s_scale;
    u->cycle = st->cycle;
    u->filter = st->filter;
    u->fog_blend = st->fog_blend;
    u->alpha_cmp = st->alpha_compare;
    u->balpha = st->blend_alpha;
    u->fb[0] = s_fb_w;
    u->fb[1] = s_fb_h;
    u->fade[0] = st->fade_from;
    u->fade[1] = st->fade_to;
    u->seed = (int)s_frames;
    u->lodn = st->lod_levels;
    for (k = 0; k < NTEX; k++) {
        const RdrTile *t = k < 2 ? &st->tile[k] : &st->lod[k - 2];
        if (k >= 2 && k - 2 >= st->lod_levels)
            break;
        if (!t->tex)
            continue;
        if (k < 2)
            u->ntex |= 1 << k;
        u->tile[k].org[0] = t->s0;
        u->tile[k].org[1] = t->t0;
        u->tile[k].org[2] = t->sscale;
        u->tile[k].org[3] = t->tscale;
        u->tile[k].size[0] = t->w;
        u->tile[k].size[1] = t->h;
        u->tile[k].size[2] = t->mask_s;
        u->tile[k].size[3] = t->mask_t;
        u->tile[k].wrap[0] = t->clamp_s;
        u->tile[k].wrap[1] = t->clamp_t;
        u->tile[k].wrap[2] = t->mirror_s;
        u->tile[k].wrap[3] = t->mirror_t;
        u->tile[k].cl[0] = t->clamp_w;
        u->tile[k].cl[1] = t->clamp_h;
    }
}

/* ten textures' set (an unused slot reads the empty one) */
static VkDescriptorSet tex_set(const int h[NTEX])
{
    VkDescriptorSetAllocateInfo da = { VK_STRUCTURE_TYPE_DESCRIPTOR_SET_ALLOCATE_INFO };
    VkDescriptorImageInfo di[NTEX];
    VkWriteDescriptorSet wr = { VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET };
    VkDescriptorSet set;
    int k;
    if (s_set_last && !memcmp(h, s_last_tex, sizeof s_last_tex))
        return s_set_last;
    da.descriptorPool = s_fr->pool;
    da.descriptorSetCount = 1;
    da.pSetLayouts = &s_lay_tex;
    if (vkAllocateDescriptorSets(s_dev, &da, &set) != VK_SUCCESS)
        return VK_NULL_HANDLE;                        /* the frame's sets are used up */
    for (k = 0; k < NTEX; k++) {
        di[k].sampler = s_nearest;
        di[k].imageView = s_tex[h[k]].view;
        di[k].imageLayout = VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL;
    }
    wr.dstSet = set;
    wr.descriptorCount = NTEX;
    wr.descriptorType = VK_DESCRIPTOR_TYPE_COMBINED_IMAGE_SAMPLER;
    wr.pImageInfo = di;
    vkUpdateDescriptorSets(s_dev, 1, &wr, 0, NULL);
    memcpy(s_last_tex, h, sizeof s_last_tex);
    s_set_last = set;
    return set;
}

/* the gathered draw, into the command buffer */
static void flush(void)
{
    VkCommandBuffer c = s_fr->cmd;
    VkDescriptorSet sets[2];
    VkPipeline p;
    int m = s_b.mode, n = s_b.count;
    long uo;
    uint32_t dyn;
    s_b.count = 0;
    if (!n || !s_in_pass)
        return;
    p = pipe_for(m >> 3, m >> 2 & 1, m >> 1 & 1, m & 1);
    if (!p || !(sets[1] = tex_set(s_b.tex)))
        return;
    uo = s_bound.ulast;
    if (uo < 0 || memcmp(&s_b.u, &s_bound.u, sizeof s_b.u)) {
        uo = ring_take(&s_fr->ubo, sizeof s_b.u, s_ubo_align);
        if (uo < 0)
            return;                                   /* the frame's ring is used up */
        memcpy(s_fr->ubo.map + uo, &s_b.u, sizeof s_b.u);
        memcpy(&s_bound.u, &s_b.u, sizeof s_b.u);
        s_bound.ulast = uo;
    }
    if (memcmp(s_b.sc, s_bound.sc, sizeof s_b.sc)) {
        VkRect2D sc;
        sc.offset.x = s_b.sc[0];
        sc.offset.y = s_b.sc[1];
        sc.extent.width = (uint32_t)(s_b.sc[2] - s_b.sc[0]);
        sc.extent.height = (uint32_t)(s_b.sc[3] - s_b.sc[1]);
        vkCmdSetScissor(c, 0, 1, &sc);
        memcpy(s_bound.sc, s_b.sc, sizeof s_b.sc);
    }
    if (p != s_bound.pipe) {
        vkCmdBindPipeline(c, VK_PIPELINE_BIND_POINT_GRAPHICS, p);
        s_bound.pipe = p;
    }
    if (sets[1] != s_bound.set || uo != s_bound.uo) {
        sets[0] = s_fr->set_ubo;
        dyn = (uint32_t)uo;
        vkCmdBindDescriptorSets(c, VK_PIPELINE_BIND_POINT_GRAPHICS, s_playout, 0, 2, sets, 1, &dyn);
        s_bound.set = sets[1];
        s_bound.uo = uo;
    }
    if (!s_bound.vtx) {                               /* the whole ring: a draw starts at its first vertex */
        VkDeviceSize off = 0;
        vkCmdBindVertexBuffers(c, 0, 1, &s_fr->vtx.buf, &off);
        s_bound.vtx = 1;
    }
    vkCmdDraw(c, (uint32_t)n, 1, (uint32_t)s_b.first, 0);
}

/* n vertices after the ones already taken (the ring holds only vertices, so a
 * batch's are one run): the first one's number, or -1 when the ring is full */
static long put_vertices(const RdrVtx *v, int n)
{
    long vo = ring_take(&s_fr->vtx, (VkDeviceSize)n * sizeof *v, sizeof *v);
    if (vo < 0)
        return -1;
    memcpy(s_fr->vtx.map + vo, v, (size_t)n * sizeof *v);
    return vo / (long)sizeof *v;
}

static void draw(const RdrState *st, const RdrVtx *v, int n, int depth)
{
    U u;
    int sc[4], h[NTEX], mode, k, same;
    long first;
    if (!s_in_pass || n <= 0)
        return;
    same = s_b.count && depth == s_b.depth && !memcmp(st, &s_b.st, sizeof *st);
    if (!same) {
        if (!rdr_scissor(st, s_sx, s_sy, s_tw, s_th, sc))
            return;
        mode = rdr_mode(st, depth);
        uniforms(st, &u);
        rdr_handles(st, h);
        for (k = 0; k < NTEX; k++)
            if (h[k] <= 0 || h[k] >= s_ntex || !s_tex[h[k]].view)
                h[k] = 0;
        same = s_b.count && mode == s_b.mode && !memcmp(sc, s_b.sc, sizeof sc) && !memcmp(h, s_b.tex, sizeof h) &&
               !memcmp(&u, &s_b.u, sizeof u);
        if (!same) {
            flush();
            s_b.mode = mode;
            memcpy(s_b.sc, sc, sizeof sc);
            memcpy(s_b.tex, h, sizeof h);
            memcpy(&s_b.u, &u, sizeof u);
        }
        memcpy(&s_b.st, st, sizeof *st);
        s_b.depth = depth;
    }
    first = put_vertices(v, n);
    if (first < 0)
        return;                                       /* the frame's ring is used up */
    if (!s_b.count)
        s_b.first = (int)first;
    s_b.count += n;
}

void rdr_triangles(const RdrState *st, const RdrVtx *v, int n)
{
    draw(st, v, n, 1);
}

void rdr_rect(const RdrState *st, float x0, float y0, float x1, float y1, float s, float t, float dsdx,
              float dtdy, int fill, const float rgba[4])
{
    RdrVtx q[RDR_RECT_VTX];
    RdrState f;
    int n;
    if (!s_in_pass)
        return;
    n = rdr_rect_vertices(st, x0, y0, x1, y1, s, t, dsdx, dtdy, fill, rgba, s_sx, s_sy, &f, q);
    draw(&f, q, n, 0);
}

void rdr_clear_depth(void)
{
    if (!s_in_pass)
        return;
    flush();
#if ONE_PASS
    {
        VkClearAttachment a;
        VkClearRect all;
        memset(&a, 0, sizeof a);
        memset(&all, 0, sizeof all);
        a.aspectMask = VK_IMAGE_ASPECT_DEPTH_BIT;
        a.clearValue.depthStencil.depth = 1.0f;
        all.rect.extent.width = (uint32_t)s_tw;
        all.rect.extent.height = (uint32_t)s_th;
        all.layerCount = 1;
        vkCmdClearAttachments(s_fr->cmd, 1, &a, 1, &all);
    }
#else
    vkCmdEndRenderPass(s_fr->cmd);
    pass_begin(1);
#endif
}

/* the blur's pictures for this size of frame: 1 when they are there */
static int small_make(void)
{
    VkDescriptorImageInfo di;
    VkWriteDescriptorSet wr = { VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET };
    int k, n;
    if (s_nsmall)
        return 1;
    if (!s_blur && !(s_blur = make_pipe(s_pass[0], s_blit_layout, s_bvs, s_bfs, 0, SAMPLES, RDR_BLEND_OPAQUE, 0,
                                        0, 0, 0, 0)))
        return 0;
    n = rdr_blur_sizes(s_tw, s_th, s_small_size);
    for (k = 0; k < n; k++)
        if (!make_image(s_small_size[k][0], s_small_size[k][1], FMT, VK_SAMPLE_COUNT_1_BIT,
                        VK_IMAGE_USAGE_TRANSFER_SRC_BIT | VK_IMAGE_USAGE_TRANSFER_DST_BIT | VK_IMAGE_USAGE_SAMPLED_BIT,
                        &s_small[k], &s_small_mem[k])) {
            small_destroy();
            return 0;
        }
    if (!(s_small_view = make_view(s_small[0], FMT, VK_IMAGE_ASPECT_COLOR_BIT))) {
        small_destroy();
        return 0;
    }
    di.sampler = s_linear;
    di.imageView = s_small_view;
    di.imageLayout = VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL;
    wr.dstSet = s_set_blur;
    wr.descriptorCount = 1;
    wr.descriptorType = VK_DESCRIPTOR_TYPE_COMBINED_IMAGE_SAMPLER;
    wr.pImageInfo = &di;
    vkUpdateDescriptorSets(s_dev, 1, &wr, 0, NULL);
    s_nsmall = n;
    return 1;
}

/* one picture copied into another of another size, bilinear. The first is there to be read, and so is the other then;
 * what that one held is lost */
static void small_copy(VkImage to, int tw, int th, VkImage from, int fw, int fh)
{
    VkImageBlit b;
    barrier(s_fr->cmd, to, VK_IMAGE_ASPECT_COLOR_BIT, VK_IMAGE_LAYOUT_UNDEFINED, VK_IMAGE_LAYOUT_TRANSFER_DST_OPTIMAL,
            0, VK_ACCESS_TRANSFER_WRITE_BIT, VK_PIPELINE_STAGE_TRANSFER_BIT | VK_PIPELINE_STAGE_FRAGMENT_SHADER_BIT,
            VK_PIPELINE_STAGE_TRANSFER_BIT);
    memset(&b, 0, sizeof b);
    b.srcSubresource.aspectMask = b.dstSubresource.aspectMask = VK_IMAGE_ASPECT_COLOR_BIT;
    b.srcSubresource.layerCount = b.dstSubresource.layerCount = 1;
    b.srcOffsets[1].x = fw;
    b.srcOffsets[1].y = fh;
    b.dstOffsets[1].x = tw;
    b.dstOffsets[1].y = th;
    b.srcOffsets[1].z = b.dstOffsets[1].z = 1;
    vkCmdBlitImage(s_fr->cmd, from, VK_IMAGE_LAYOUT_TRANSFER_SRC_OPTIMAL, to, VK_IMAGE_LAYOUT_TRANSFER_DST_OPTIMAL, 1, &b,
                   VK_FILTER_LINEAR);
    barrier(s_fr->cmd, to, VK_IMAGE_ASPECT_COLOR_BIT, VK_IMAGE_LAYOUT_TRANSFER_DST_OPTIMAL,
            VK_IMAGE_LAYOUT_TRANSFER_SRC_OPTIMAL, VK_ACCESS_TRANSFER_WRITE_BIT, VK_ACCESS_TRANSFER_READ_BIT,
            VK_PIPELINE_STAGE_TRANSFER_BIT, VK_PIPELINE_STAGE_TRANSFER_BIT);
}

/* The pass ends as a frame does, and another begins with the blurred picture */
void rdr_blur(void)
{
    VkRect2D sc;
    int k;
    if (!s_in_pass || !small_make())
        return;
    flush();
    vkCmdEndRenderPass(s_fr->cmd);
    barrier(s_fr->cmd, s_color, VK_IMAGE_ASPECT_COLOR_BIT, VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL,
            VK_IMAGE_LAYOUT_TRANSFER_SRC_OPTIMAL, VK_ACCESS_COLOR_ATTACHMENT_WRITE_BIT, VK_ACCESS_TRANSFER_READ_BIT,
            VK_PIPELINE_STAGE_COLOR_ATTACHMENT_OUTPUT_BIT | VK_PIPELINE_STAGE_TRANSFER_BIT, VK_PIPELINE_STAGE_TRANSFER_BIT);
    small_copy(s_small[0], s_small_size[0][0], s_small_size[0][1], s_color, s_tw, s_th);
    for (k = 1; k < s_nsmall; k++)
        small_copy(s_small[k], s_small_size[k][0], s_small_size[k][1], s_small[k - 1], s_small_size[k - 1][0],
                   s_small_size[k - 1][1]);
    for (k = s_nsmall - 1; k > 0; k--)
        small_copy(s_small[k - 1], s_small_size[k - 1][0], s_small_size[k - 1][1], s_small[k], s_small_size[k][0],
                   s_small_size[k][1]);
    barrier(s_fr->cmd, s_small[0], VK_IMAGE_ASPECT_COLOR_BIT, VK_IMAGE_LAYOUT_TRANSFER_SRC_OPTIMAL,
            VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL, VK_ACCESS_TRANSFER_WRITE_BIT, VK_ACCESS_SHADER_READ_BIT,
            VK_PIPELINE_STAGE_TRANSFER_BIT, VK_PIPELINE_STAGE_FRAGMENT_SHADER_BIT);
    pass_begin(0);                                    /* (it takes s_color as it is: it writes all of it) */
    sc.offset.x = sc.offset.y = 0;
    sc.extent.width = (uint32_t)s_tw;
    sc.extent.height = (uint32_t)s_th;
    vkCmdSetScissor(s_fr->cmd, 0, 1, &sc);
    vkCmdBindPipeline(s_fr->cmd, VK_PIPELINE_BIND_POINT_GRAPHICS, s_blur);
    vkCmdBindDescriptorSets(s_fr->cmd, VK_PIPELINE_BIND_POINT_GRAPHICS, s_blit_layout, 0, 1, &s_set_blur, 0, NULL);
#if defined(__ANDROID__)
    vkCmdPushConstants(s_fr->cmd, s_blit_layout, VK_SHADER_STAGE_VERTEX_BIT, 0, sizeof k_turns[0], k_turns[0]);
#else
    vkCmdPushConstants(s_fr->cmd, s_blit_layout, VK_SHADER_STAGE_VERTEX_BIT, 0, sizeof rdr_whole, rdr_whole);
#endif
    vkCmdDraw(s_fr->cmd, 4, 1, 0, 0);
    s_bound.pipe = VK_NULL_HANDLE;                    /* these are bound anew */
    s_bound.set = VK_NULL_HANDLE;
    s_bound.uo = -1;
    memset(s_bound.sc, 0, sizeof s_bound.sc);
}

void rdr_frame_end(void)
{
    VkSubmitInfo si = { VK_STRUCTURE_TYPE_SUBMIT_INFO };
    VkPipelineStageFlags wait_st = VK_PIPELINE_STAGE_COLOR_ATTACHMENT_OUTPUT_BIT;
    uint32_t img = s_image;
    int show = s_shows;
    VkCommandBuffer cmds[2];
    uint32_t ncmd = 0;
    if (!s_recording)
        return;
    if (s_in_pass) {
        flush();
        vkCmdEndRenderPass(s_fr->cmd);
        s_in_pass = 0;
    }
    s_shows = 0;
    if (show) {
        VkRenderPassBeginInfo rb = { VK_STRUCTURE_TYPE_RENDER_PASS_BEGIN_INFO };
        VkClearValue black;
        VkViewport v;
        VkRect2D sc;
        memset(&black, 0, sizeof black);
        black.color.float32[3] = 1.0f;
        rb.renderPass = s_blit_pass;
        rb.framebuffer = s_swap_fb[img];
        rb.renderArea.extent.width = s_swap_w;
        rb.renderArea.extent.height = s_swap_h;
        rb.clearValueCount = 1;
        rb.pClearValues = &black;
        vkCmdBeginRenderPass(s_fr->cmd, &rb, VK_SUBPASS_CONTENTS_INLINE);
        v.x = v.y = 0;
        v.width = (float)s_swap_w;
        v.height = (float)s_swap_h;
        v.minDepth = 0;
        v.maxDepth = 1;
        sc.offset.x = sc.offset.y = 0;
        sc.extent.width = s_swap_w;
        sc.extent.height = s_swap_h;
        vkCmdSetViewport(s_fr->cmd, 0, 1, &v);
        vkCmdSetScissor(s_fr->cmd, 0, 1, &sc);
        vkCmdBindPipeline(s_fr->cmd, VK_PIPELINE_BIND_POINT_GRAPHICS, s_blit);
        vkCmdBindDescriptorSets(s_fr->cmd, VK_PIPELINE_BIND_POINT_GRAPHICS, s_blit_layout, 0, 1, &s_set_blit, 0, NULL);
#if defined(__ANDROID__)
        vkCmdPushConstants(s_fr->cmd, s_blit_layout, VK_SHADER_STAGE_VERTEX_BIT, 0, sizeof k_turns[0],
                           k_turns[quarters(s_turn)]);
#else
        vkCmdPushConstants(s_fr->cmd, s_blit_layout, VK_SHADER_STAGE_VERTEX_BIT, 0, sizeof rdr_whole, rdr_whole);
#endif
        vkCmdDraw(s_fr->cmd, 4, 1, 0, 0);
        vkCmdEndRenderPass(s_fr->cmd);
    }
    vkEndCommandBuffer(s_fr->cmd);
    s_recording = 0;
    if (s_up_rec) {                                   /* the textures made for it, first */
        vkEndCommandBuffer(s_fr->upcmd);
        s_up_rec = 0;
        cmds[ncmd++] = s_fr->upcmd;
    }
    cmds[ncmd++] = s_fr->cmd;
    si.commandBufferCount = ncmd;
    si.pCommandBuffers = cmds;
    if (show) {
        si.waitSemaphoreCount = 1;
        si.pWaitSemaphores = &s_fr->acquire;
        si.pWaitDstStageMask = &wait_st;
        si.signalSemaphoreCount = 1;
        si.pSignalSemaphores = &s_sem_done[img];
    }
    vkResetFences(s_dev, 1, &s_fr->fence);
#if defined(__ANDROID__)
    {
        VkResult r = vkQueueSubmit(s_queue, 1, &si, s_fr->fence);
        if (r == VK_ERROR_DEVICE_LOST) {              /* no picture comes after this: say so once, and end */
            static int told;
            if (!told++) {
                fprintf(stderr, "rdr_vulkan: device lost\n");
                host_android_fail("The phone's graphics driver has stopped. What was saved is kept; "
                                  "please start Snowboard Kids 2 again.");
            }
            return;
        }
        if (!VK_OK(r))
            return;
    }
#else
    if (!VK_OK(vkQueueSubmit(s_queue, 1, &si, s_fr->fence)))
        return;
#endif
    s_fr->submitted = 1;
    s_open = 0;
    if (show) {
        VkPresentInfoKHR pr = { VK_STRUCTURE_TYPE_PRESENT_INFO_KHR };
        VkResult r;
        pr.waitSemaphoreCount = 1;
        pr.pWaitSemaphores = &s_sem_done[img];
        pr.swapchainCount = 1;
        pr.pSwapchains = &s_swap;
        pr.pImageIndices = &img;
        r = vkQueuePresentKHR(s_queue, &pr);
#if defined(__ANDROID__)
        /* (VK_SUBOPTIMAL_KHR is about size and turn, which rdr_wait looks at itself, and may be said
         * for as long as the system likes) */
        if (r == VK_ERROR_SURFACE_LOST_KHR)
            surface_drop();
        else if (r == VK_ERROR_OUT_OF_DATE_KHR)
            swap_destroy();
#else
        if (r == VK_ERROR_OUT_OF_DATE_KHR || r == VK_SUBOPTIMAL_KHR)
            swap_destroy();
#endif
    }
}

/* the last frame read back (for screenshots only: it waits for the GPU) */
const uint32_t *rdr_frame_pixels(int *w, int *h)
{
    VkCommandBuffer c;
    VkBufferImageCopy cp;
    VkDeviceSize n;
    if (!s_dev || !s_color) {
        *w = *h = 0;
        return NULL;
    }
    frame_wait();
    n = (VkDeviceSize)s_tw * (VkDeviceSize)s_th * 4;
    if (n > s_read_size) {
        void *m = NULL;
        if (s_read_buf) {
            vkDestroyBuffer(s_dev, s_read_buf, NULL);
            vkFreeMemory(s_dev, s_read_mem, NULL);
        }
        if (!make_buffer(n, VK_BUFFER_USAGE_TRANSFER_DST_BIT, &s_read_buf, &s_read_mem, &m)) {
            s_read_buf = VK_NULL_HANDLE;
            s_read_size = 0;
            *w = *h = 0;
            return NULL;
        }
        s_read_map = (uint8_t *)m;
        s_read_size = n;
        s_pixels = (uint32_t *)realloc(s_pixels, (size_t)n);
    }
    c = once_begin();
    barrier(c, s_color, VK_IMAGE_ASPECT_COLOR_BIT, VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL,
            VK_IMAGE_LAYOUT_TRANSFER_SRC_OPTIMAL, VK_ACCESS_SHADER_READ_BIT, VK_ACCESS_TRANSFER_READ_BIT,
            VK_PIPELINE_STAGE_FRAGMENT_SHADER_BIT, VK_PIPELINE_STAGE_TRANSFER_BIT);
    memset(&cp, 0, sizeof cp);
    cp.imageSubresource.aspectMask = VK_IMAGE_ASPECT_COLOR_BIT;
    cp.imageSubresource.layerCount = 1;
    cp.imageExtent.width = (uint32_t)s_tw;
    cp.imageExtent.height = (uint32_t)s_th;
    cp.imageExtent.depth = 1;
    vkCmdCopyImageToBuffer(c, s_color, VK_IMAGE_LAYOUT_TRANSFER_SRC_OPTIMAL, s_read_buf, 1, &cp);
    barrier(c, s_color, VK_IMAGE_ASPECT_COLOR_BIT, VK_IMAGE_LAYOUT_TRANSFER_SRC_OPTIMAL,
            VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL, VK_ACCESS_TRANSFER_READ_BIT, VK_ACCESS_SHADER_READ_BIT,
            VK_PIPELINE_STAGE_TRANSFER_BIT, VK_PIPELINE_STAGE_FRAGMENT_SHADER_BIT);
    once_end(c);
    memcpy(s_pixels, s_read_map, (size_t)n);          /* BGRA = 0xAARRGGBB little-endian */
    *w = s_tw;
    *h = s_th;
    return s_pixels;
}
