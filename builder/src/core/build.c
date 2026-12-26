/* build.c: checking the player's ROM and assembling the build.
 *
 * What the builder ships of a game is what the game's own package scripts make
 * (native/sbk1, native/sbk2: package_app.sh, package_ios.sh, ...), without the game's data.
 * A build is a copy of that with the data, sbkdata.bin, put in:
 *
 *   Mac      Snowboard Kids 2.app        Contents/Resources/sbkdata.bin, sealed anew
 *   iPhone   Snowboard Kids 2.ipa        in the app, which is signed with the player's Xcode
 *                                        signing when this Mac has it (rb_ios_signing), else not
 *   Windows  Snowboard Kids 2\           beside snowboardkids2.exe
 *   Linux    Snowboard Kids 2/           beside snowboardkids2
 *   Android  Snowboard Kids 2.apk        assets/sbkdata.bin, signed with the player's own key (apk.c)
 *
 * The data: what the build needs of the ROM is written to a file in a work folder, the game
 * for this system is run there with --convert to make sbkdata.bin of it, and the work folder
 * is deleted. A phone's game cannot run here; this system's makes the same file for it, for
 * the data is laid out alike in all of them (build.sh compares the layouts before it ships them).
 *
 * The build is made in a hidden folder beside its destination and renamed into place when
 * complete; an earlier build is replaced only when it carries this builder's marker. */
#include <stdlib.h>
#include <string.h>
#include "rb_int.h"
#include "games.h"              /* made by build.sh: what of each ROM is data, each game's layout */

#define MARKER ".snowboard-kids-builder"
#define APK_MARKER "assets/snowboard-kids-builder.txt"
#define PACK "sbkdata.bin"

#if defined(__APPLE__)
enum { HERE = RB_MACOS };
#elif defined(_WIN32)
enum { HERE = RB_WINDOWS };
#elif defined(__aarch64__)
enum { HERE = RB_LINUX_ARM };
#else
enum { HERE = RB_LINUX_X86 };
#endif

static const struct {
    const char *name, *dir, *exe, *what, *rom, *md5;
    uint32_t size;              /* the ROM's */
    const rb_rom_part *parts;
} k_game[RB_GAMES] = {
    { "Snowboard Kids", "sbk1", "snowboardkids", "The 1997 Nintendo 64 game, from your cartridge ROM (USA).",
      "Snowboard Kids (USA)", RB_SBK1_ROM_MD5, 0x800000, k_sbk1_rom },
    { "Snowboard Kids 2", "sbk2", "snowboardkids2", "Its 1999 sequel, from your cartridge ROM (USA).",
      "Snowboard Kids 2 (USA)", RB_SBK2_ROM_MD5, 0x1000000, k_sbk2_rom },
};
static const uint64_t k_layout[RB_GAMES] = { RB_SBK1_LAYOUT, RB_SBK2_LAYOUT };

static const struct { const char *name, *arg, *dir, *ext; } k_target[RB_TARGETS] = {
    { "Mac", "mac", "mac", ".app" },
    { "iPhone and iPad", "ios", "ios", ".ipa" },
    { "Windows", "windows", "windows", "" },
    { "Linux (x86-64)", "linux-x86_64", "linux-x86_64", " (x86-64)" },
    { "Linux (ARM)", "linux-arm64", "linux-arm64", " (ARM)" },
    { "Android (ARM)", "android-arm64", "android-arm64.apk", ".apk" },
    { "Android (x86-64)", "android-x86_64", "android-x86_64.apk", " (x86-64).apk" },
};

const char *rb_game_name(int g) { return k_game[g].name; }
const char *rb_game_what(int g) { return k_game[g].what; }
const char *rb_rom_name(int g) { return k_game[g].rom; }
const char *rb_rom_md5(int g) { return k_game[g].md5; }
const char *rb_target_name(int t) { return k_target[t].name; }
const char *rb_target_arg_of(int t) { return k_target[t].arg; }
int rb_runs_here(int t) { return t == (int)HERE; }
int rb_is_android(int t) { return t == RB_ANDROID_ARM || t == RB_ANDROID_X86; }

static int is_linux(int t) { return t == RB_LINUX_X86 || t == RB_LINUX_ARM; }

int rb_targets(int out[RB_TARGETS])
{
    int n = 0;
    out[n++] = HERE;
    if ((int)HERE == RB_MACOS)
        out[n++] = RB_IOS;
    if (is_linux(HERE))
        out[n++] = (int)HERE == RB_LINUX_X86 ? RB_LINUX_ARM : RB_LINUX_X86;
    out[n++] = RB_ANDROID_ARM;
    out[n++] = RB_ANDROID_X86;
    return n;
}

int rb_target_arg(const char *s)
{
    int t[RB_TARGETS], n = rb_targets(t), i;
    if (is_linux(HERE) && !strcmp(s, "linux"))
        return HERE;
    if (!strcmp(s, "android"))
        return RB_ANDROID_ARM;
    for (i = 0; i < n; i++)
        if (!strcmp(s, k_target[t[i]].arg))
            return t[i];
    return -1;
}

int rb_game_arg(const char *s)
{
    return !strcmp(s, "1") || !strcmp(s, "sbk1") ? RB_SBK1 : !strcmp(s, "2") || !strcmp(s, "sbk2") ? RB_SBK2 : -1;
}

const char *rb_output_name(int g, int t)
{
    static char buf[RB_GAMES][RB_TARGETS][64];
    snprintf(buf[g][t], sizeof buf[g][t], "%s%s", k_game[g].name, is_linux(t) && rb_runs_here(t) ? "" : k_target[t].ext);
    return buf[g][t];
}

void rb_output_path(const rb_job *job, char *out, size_t n)
{
    char dest[2048];
    rb_abspath(dest, sizeof dest, job->dest_dir);
    rb_join(out, n, dest, rb_output_name(job->game, job->target));
}

/* where a build's program is in it (`root`: the build) */
static void program_in(int g, int t, const char *root, char *out, size_t n)
{
    char rel[128];
    snprintf(rel, sizeof rel, "%s%s%s", t == RB_MACOS ? "Contents/MacOS/" : "", k_game[g].exe, t == RB_WINDOWS ? ".exe" : "");
    rb_join(out, n, root, rel);
}

void rb_program_path(const rb_job *job, char *out, size_t n)
{
    char root[2048];
    rb_output_path(job, root, sizeof root);
    program_in(job->game, job->target, root, out, n);
}

/* ---- the ROM ----------------------------------------------------------------------------- */
static void md5_of(const uint8_t *p, size_t n, char hex[33])
{
    rb_md5 m;
    uint8_t d[16];
    rb_md5_init(&m);
    rb_md5_update(&m, p, n);
    rb_md5_final(&m, d);
    rb_md5_hex(d, hex);
}

/* into the cartridge's own (.z64) byte order; what order it was in */
static const char *rom_z64(uint8_t *r, size_t n)
{
    size_t i;
    if (n < 4)
        return ".z64";
    if (r[0] == 0x37 && r[1] == 0x80) {                     /* the bytes of each half swapped */
        for (i = 0; i + 1 < n; i += 2) {
            uint8_t t = r[i];
            r[i] = r[i + 1];
            r[i + 1] = t;
        }
        return ".v64";
    }
    if (r[0] == 0x40 && r[1] == 0x12) {                     /* of each word */
        for (i = 0; i + 3 < n; i += 4) {
            uint8_t a = r[i], b = r[i + 1];
            r[i] = r[i + 3];
            r[i + 1] = r[i + 2];
            r[i + 2] = b;
            r[i + 3] = a;
        }
        return ".n64";
    }
    return ".z64";
}

/* the file, read, in .z64 order, checked against the game; NULL: it cannot be read */
static uint8_t *load_rom(const char *path, int game, size_t *n, rb_check *c)
{
    uint8_t *r = rb_read_file(path, n);
    const char *order;
    char z[33];
    int g;
    memset(c, 0, sizeof *c);
    if (!r) {
        snprintf(c->note, sizeof c->note, "The file could not be read.");
        return NULL;
    }
    md5_of(r, *n, c->md5);
    order = rom_z64(r, *n);
    md5_of(r, *n, z);
    c->ok = !strcmp(z, k_game[game].md5);
    if (c->ok) {
        if (strcmp(order, ".z64"))
            snprintf(c->note, sizeof c->note, "%s, a %s dump: in .z64 byte order its MD5 is the expected one.", k_game[game].rom, order);
        return r;
    }
    for (g = 0; g < RB_GAMES; g++)
        if (!strcmp(z, k_game[g].md5)) {
            snprintf(c->note, sizeof c->note, "This is %s. To build %s, go back and choose it.", k_game[g].rom, k_game[g].name);
            return r;
        }
    snprintf(c->note, sizeof c->note, "This is not %s.", k_game[game].rom);
    return r;
}

int rb_check_rom(const char *path, int game, rb_check *out)
{
    size_t n;
    free(load_rom(path, game, &n, out));
    return out->ok;
}

/* ---- the output ------------------------------------------------------------------------- */
/* a game's piece of what the builder ships */
static void shipped(int g, const char *name, char *out, size_t n)
{
    char dir[2048], game[2048];
    rb_host_games(dir, sizeof dir);
    rb_join(game, sizeof game, dir, k_game[g].dir);
    rb_join(out, n, game, name);
}

#ifdef __APPLE__
static int ios_sign(int game, const char *verb, const char *app, char *out, size_t n)
{
    char dir[2048], sh[2048];
    const char *argv[] = { "sh", sh, verb, k_game[game].exe, app, NULL };
    rb_host_games(dir, sizeof dir);
    rb_join(sh, sizeof sh, dir, "ios_sign.sh");
    return rb_run("/bin/sh", argv, NULL, NULL, out, n) == 0;
}
#endif

int rb_ios_signing(int game, char *desc, size_t n)
{
#ifdef __APPLE__
    char line[2048];
    if (!ios_sign(game, "check", NULL, line, sizeof line) || !line[0])
        return 0;
    line[strcspn(line, "\t\n")] = 0;                        /* the certificate's name */
    snprintf(desc, n, "%s", line);
    return 1;
#else
    (void)game, (void)desc, (void)n;
    return 0;
#endif
}

/* the app inside the .ipa */
static void ios_app(int g, const char *root, char *out, size_t n)
{
    char rel[128];
    snprintf(rel, sizeof rel, "Payload/%s.app", k_game[g].name);
    rb_join(out, n, root, rel);
}

/* where a folder's data goes: the Mac app's Resources, the iPhone's app, the folder itself */
static void data_dir(int g, int t, const char *root, char *out, size_t n)
{
    if (t == RB_MACOS)
        rb_join(out, n, root, "Contents/Resources");
    else if (t == RB_IOS)
        ios_app(g, root, out, n);
    else
        snprintf(out, n, "%s", root);
}

/* an .ipa is a zip: this builder's has its marker among the names */
static int ipa_ours(int g, const char *path)
{
    char name[160];
    size_t n = 0, i, k = (size_t)snprintf(name, sizeof name, "Payload/%s.app/" MARKER, k_game[g].name);
    char *d = rb_read_file(path, &n);
    int ours = 0;
    for (i = 0; d && !ours && i + k <= n; i++)
        ours = d[i] == 'P' && !memcmp(d + i, name, k);
    free(d);
    return ours;
}

int rb_output_exists(const rb_job *job, int *ours)
{
    char out[2048], dir[2048], mk[2048];
    rb_output_path(job, out, sizeof out);
    if (!rb_exists(out))
        return 0;
    if (ours) {
        if (job->target == RB_IOS) {
            *ours = ipa_ours(job->game, out);
        } else if (rb_is_android(job->target)) {
            *ours = rb_apk_has(out, APK_MARKER);
        } else {
            data_dir(job->game, job->target, out, dir, sizeof dir);
            rb_join(mk, sizeof mk, dir, MARKER);
            *ours = rb_exists(mk);
        }
    }
    return 1;
}

/* ---- the build ---------------------------------------------------------------------------- */
typedef struct ctx {
    const rb_job *job;
    rb_progress cb;
    void *cctx;
    volatile int *cancel;
    char *err;
    size_t errlen;
    char out[2048];             /* where the build will be */
    char root[2048];            /* the hidden folder it is made in */
    char work[2048];            /* the conversion's, in that */
} ctx;

/* the next step; 0: the player has stopped the build */
static int step(ctx *c, double f, const char *s)
{
    if (c->cancel && *c->cancel) {
        rb_err(c->err, c->errlen, "stopped");
        return 0;
    }
    if (c->cb)
        c->cb(c->cctx, f, s);
    return 1;
}

static int fail(ctx *c, const char *what, const char *path)
{
    rb_err(c->err, c->errlen, "%s %s", what, path);
    return 0;
}

/* the hidden folder, with the game in it */
static int stage(ctx *c)
{
    char dest[2048], hidden[128], from[2048], to[2048];
    int g = c->job->game, t = c->job->target;
    rb_abspath(dest, sizeof dest, c->job->dest_dir);
    if (!rb_is_dir(dest) && !rb_mkdirs(dest))
        return fail(c, "cannot make the folder", dest);
    snprintf(hidden, sizeof hidden, ".%s.building", rb_output_name(g, t));
    rb_join(c->root, sizeof c->root, dest, hidden);
    if (rb_exists(c->root) && !rb_rmtree(c->root))          /* a build that stopped partway */
        return fail(c, "cannot clear", c->root);
    rb_join(c->work, sizeof c->work, c->root, ".convert");
    if (!rb_mkdirs(c->work))
        return fail(c, "cannot write in (is it writable?)", dest);
    if (rb_is_android(t))
        return 1;                                           /* (made whole in finish) */
    shipped(g, k_target[t].dir, from, sizeof from);
    if (!rb_is_dir(from))
        return fail(c, "the builder is missing a part of itself; download it again, and unzip all of it. Missing:", from);
    if (t == RB_IOS)
        ios_app(g, c->root, to, sizeof to);
    else
        snprintf(to, sizeof to, "%s", c->root);
    if (!rb_copy_tree(from, to))
        return fail(c, "cannot copy the game to", to);
    return 1;
}

/* what the game's converter reads: the ROM from where its data begins to its end, with zeros
 * where code is (as native/sbk1 and sbk2's tools/assets.py) */
static int rom_data(ctx *c)
{
    char path[2048];
    int g = c->job->game, ok, i;
    size_t n = 0;
    rb_check ck;
    const rb_rom_part *p = k_game[g].parts;
    uint8_t *r = load_rom(c->job->rom, g, &n, &ck);
    if (!r)
        return fail(c, "cannot read the ROM", c->job->rom);
    if (n != k_game[g].size || (!ck.ok && !c->job->unchecked)) {
        if (n != k_game[g].size)
            rb_err(c->err, c->errlen, "%s is %lu bytes; a ROM of %s has %lu", c->job->rom, (unsigned long)n, k_game[g].rom,
                   (unsigned long)k_game[g].size);
        else
            rb_err(c->err, c->errlen, "%s", ck.note);
        free(r);
        return 0;
    }
    for (i = 1; p[i].to; i++)
        memset(r + p[i].from, 0, p[i].to - p[i].from);
    rb_join(path, sizeof path, c->work, "romdata.tmp");
    ok = rb_write_file(path, r + p[0].from, n - p[0].from);
    free(r);
    return ok ? 1 : fail(c, "cannot write", path);
}

/* this system's game run with --convert in the work folder: the names it is given are plain,
 * so that no path goes through the system's narrow strings */
static int convert(ctx *c)
{
    static const char *const argv[] = { "convert", "--convert", PACK, NULL };
    static const char *const env[] = { "SBK_ROMDATA=romdata.tmp", NULL };
    char from[2048], root[2048], exe[2048], out[4096], pack[2048];
    int g = c->job->game, st, i;
    uint8_t h[16] = { 0 };
    uint64_t hash = 0;
    FILE *f;
    if (c->job->target == HERE) {
        program_in(g, HERE, c->root, exe, sizeof exe);
    } else {
        shipped(g, k_target[HERE].dir, root, sizeof root);
        program_in(g, HERE, root, from, sizeof from);
        rb_join(exe, sizeof exe, c->work, HERE == RB_WINDOWS ? "convert.exe" : "convert");
        if (!rb_copy_file(from, exe))
            return fail(c, "cannot copy the game to", exe);
    }
    rb_set_exec(exe);
    st = rb_run(exe, argv, c->work, env, out, sizeof out);
    if (st != 0) {
        size_t k = strlen(out);
        rb_err(c->err, c->errlen, "converting the game's data failed (%d)%s%s", st, k ? ": " : "", k > 600 ? out + k - 600 : out);
        return 0;
    }
    rb_join(pack, sizeof pack, c->work, PACK);
    if ((f = rb_fopen(pack, "rb")) != NULL) {
        if (fread(h, 1, sizeof h, f) != sizeof h)
            memset(h, 0, sizeof h);
        fclose(f);
    }
    for (i = 7; i >= 0; i--)
        hash = hash << 8 | h[8 + i];
    if (memcmp(h, "SBKPACK\1", 8) || hash != k_layout[g])
        return fail(c, "the conversion did not make the game's data in", pack);
    return 1;
}

static int android(ctx *c, const char *pack, const char *staged)
{
    static const char ver[] = RB_PRODUCT " " RB_VERSION "\n";
    char from[2048];
    rb_asset add[2] = { { APK_MARKER, ver, sizeof ver - 1 }, { "assets/" PACK, NULL, 0 } };
    void *d = rb_read_file(pack, &add[1].n);
    int ok;
    if (!d)
        return fail(c, "cannot read", pack);
    add[1].data = d;
    shipped(c->job->game, k_target[c->job->target].dir, from, sizeof from);
    ok = rb_apk_make(from, add, 2, staged, c->err, c->errlen);
    free(d);
    return ok;
}

#ifdef __APPLE__
static int run_tool(ctx *c, const char *const argv[], const char *what)
{
    char out[2048];
    size_t k;
    if (rb_run(argv[0], argv, NULL, NULL, out, sizeof out) == 0)
        return 1;
    k = strlen(out);
    rb_err(c->err, c->errlen, "%s failed: %s", what, k > 600 ? out + k - 600 : out);
    return 0;
}

static int apple(ctx *c, const char *staged)
{
    char app[2048], payload[2048], who[512], out[2048];
    if (c->job->target == RB_MACOS) {                       /* sealed as a whole, by nobody (ad hoc) */
        const char *argv[] = { "/usr/bin/codesign", "--force", "--sign", "-", c->root, NULL };
        return step(c, 0.92, "Signing the app") && run_tool(c, argv, "signing the app");
    }
    ios_app(c->job->game, c->root, app, sizeof app);
    if (rb_ios_signing(c->job->game, who, sizeof who)) {
        size_t k;
        if (!step(c, 0.90, "Signing the app with your Xcode signing"))
            return 0;
        if (!ios_sign(c->job->game, "sign", app, out, sizeof out)) {
            k = strlen(out);
            rb_err(c->err, c->errlen, "signing the app with \"%s\" failed; check your certificate in Xcode. %s", who,
                   k > 500 ? out + k - 500 : out);
            return 0;
        }
    }
    rb_join(payload, sizeof payload, c->root, "Payload");
    {
        const char *argv[] = { "/usr/bin/ditto", "-c", "-k", "--norsrc", "--keepParent", payload, staged, NULL };
        return step(c, 0.94, "Packing the .ipa") && run_tool(c, argv, "packing the .ipa");
    }
}
#endif

/* the data put in, the whole sealed and moved into place */
static int finish(ctx *c)
{
    char pack[2048], dir[2048], to[2048], staged[2048];
    int g = c->job->game, t = c->job->target, ours = 0;
    int file = t == RB_IOS || rb_is_android(t);             /* the build is one file, made in the folder */
    rb_join(pack, sizeof pack, c->work, PACK);
    if (file)
        rb_join(staged, sizeof staged, c->root, t == RB_IOS ? "game.ipa" : "game.apk");
    else
        snprintf(staged, sizeof staged, "%s", c->root);
    if (rb_is_android(t)) {
        if (!step(c, 0.85, "Packing and signing the .apk") || !android(c, pack, staged))
            return 0;
    } else {
        data_dir(g, t, c->root, dir, sizeof dir);
        rb_join(to, sizeof to, dir, PACK);
        if (!rb_rename(pack, to))
            return fail(c, "cannot write", to);
        rb_join(to, sizeof to, dir, MARKER);
        if (!rb_write_file(to, RB_VERSION "\n", strlen(RB_VERSION "\n")))
            return fail(c, "cannot write", to);
    }
    if (!rb_rmtree(c->work))
        return fail(c, "cannot clear", c->work);
#ifdef __APPLE__
    if (!rb_is_android(t) && !apple(c, staged))
        return 0;
#endif
    if (!step(c, 0.98, "Moving the build into place"))
        return 0;
    if (rb_output_exists(c->job, &ours)) {
        if (!ours) {
            rb_err(c->err, c->errlen, "%s already exists and was not made by this builder; move it away or pick another folder", c->out);
            return 0;
        }
        if (!rb_rmtree(c->out))
            return fail(c, "cannot replace the earlier build (is the game running?) at", c->out);
    }
    if (!rb_rename(staged, c->out))
        return fail(c, "cannot move the build into place at", c->out);
    if (file)
        rb_rmtree(c->root);
    return 1;
}

int rb_build(const rb_job *job, rb_progress cb, void *cctx, volatile int *cancel, char *err, size_t errlen)
{
    ctx c;
    char say[128];
    int ok;
    memset(&c, 0, sizeof c);
    c.job = job;
    c.cb = cb;
    c.cctx = cctx;
    c.cancel = cancel;
    c.err = err;
    c.errlen = errlen;
    if (err && errlen)
        err[0] = 0;
    rb_output_path(job, c.out, sizeof c.out);
    snprintf(say, sizeof say, "Converting %s's data for the game", k_game[job->game].name);
    ok = step(&c, 0.02, "Copying the game") && stage(&c) &&
         step(&c, 0.10, "Reading the ROM") && rom_data(&c) &&
         step(&c, 0.20, say) && convert(&c) &&
         step(&c, 0.80, "Putting the data in") && finish(&c);
    if (!ok) {
        if (c.root[0])
            rb_rmtree(c.root);                              /* leave nothing half-made behind */
        if (err && errlen && !err[0])
            rb_err(err, errlen, "the build failed");
    } else if (cb) {
        cb(cctx, 1.0, "Done");
    }
    return ok;
}
