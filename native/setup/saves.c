/* saves.c: where a release on a computer keeps the player's saves and settings: with the game itself, not among the
 * system's folders for programs.
 *
 *   Windows, Linux   saves, beside the game
 *   macOS            "Snowboard Kids Saves", beside the app (nothing can be written inside it: that breaks its signature)
 *
 * (An iPhone's and an Android phone's are inside the app as it is.) The first time there is no such folder, the saves of
 * the copy of the game that was played last are copied into it: its place is noted in saves-folder.txt in the player's
 * own folder (setup_home). Without a note they are those of a game from before this one, which were in the system's
 * folder (host_old_save_dir). What is copied stays where it was as well.
 *
 * Where the game's own folder cannot be written (an app that macOS runs from a read-only copy until it is moved; a folder
 * that only an administrator can change), they are in the system's folder, as they were before; if there are none in it
 * yet, those of the copy played last are copied there. SBK_SAVEDIR names another folder, and then this one is used as it
 * is. */
#include <stdlib.h>
#include <string.h>
#include "setup.h"
#include "host.h"

#define NOTE "saves-folder.txt"

static int can_write(const char *dir)
{
    char p[2300];
    int ok;
    setup_join(p, sizeof p, dir, "." SETUP_EXE "-write");
    ok = setup_write_file(p, "x", 1);
    setup_rmtree(p);
    return ok;
}

static int noted(char *out, size_t n)
{
    char p[2300], *t;
    size_t k = 0;
    out[0] = 0;
    if (!setup_home())
        return 0;
    setup_join(p, sizeof p, setup_home(), NOTE);
    if (!(t = setup_read_file(p, &k)))
        return 0;
    if (k < n) {
        memcpy(out, t, k);
        out[k] = 0;
    }
    free(t);
    return out[0] && setup_is_dir(out);
}

static void note(const char *dir)
{
    char p[2300], was[2048];
    if (!setup_home() || (noted(was, sizeof was) && !strcmp(was, dir)) || !setup_mkdirs(setup_home()))
        return;
    setup_join(p, sizeof p, setup_home(), NOTE);
    setup_write_file(p, dir, strlen(dir));
}

/* not one of the saves, but what a release keeps in the same folder of the system */
static int own(const char *name)
{
    return !strcmp(name, NOTE) || !strcmp(name, "data-folder.txt") || !strcmp(name, "log.txt");
}

/* (setup_each_file) stops at the first of the saves */
static int no_save(void *ctx, const char *name) { (void)ctx; return own(name); }

/* one file of the saves copied; ctx: { the folder it is in, the one it goes to } */
static int bring(void *ctx, const char *name)
{
    const char *const *d = (const char *const *)ctx;
    char a[2300], b[2300];
    size_t n = 0;
    void *p;
    int ok;
    if (own(name))
        return 1;
    setup_join(a, sizeof a, d[0], name);
    setup_join(b, sizeof b, d[1], name);
    if (!setup_file_size(a))
        return 1;
    p = setup_read_file(a, &n);
    ok = p && setup_write_file(b, p, n);
    free(p);
    return ok;
}

/* the folder made, with the saves there are: whole, or not at all */
static int begin(const char *dir, const char *from)
{
    char made[2100];
    const char *ctx[2] = { from, made };
    snprintf(made, sizeof made, "%s.new", dir);
    setup_rmtree(made);
    if (setup_mkdirs(made) && (!setup_is_dir(from) || setup_each_file(from, bring, ctx)) && setup_rename(made, dir))
        return 1;
    setup_rmtree(made);
    return 0;
}

const char *setup_old_dir(void)
{
    const char *e = getenv("SBK_HOMEDIR");
    return e && e[0] ? e : host_old_save_dir();
}

const char *host_save_dir(void)
{
    static char dir[2048];
    char last[2048];
    const char *e = getenv("SBK_SAVEDIR"), *old, *beside;
    if (dir[0])
        return dir;
    old = setup_old_dir();
    beside = setup_saves_beside();
    if (e && e[0]) {
        snprintf(dir, sizeof dir, "%s", host_old_save_dir());
        return dir;
    }
    if (!noted(last, sizeof last))
        snprintf(last, sizeof last, "%s", old);
    if (beside)
        setup_join(dir, sizeof dir, beside, SETUP_SAVES);
    if (!beside || (!setup_is_dir(dir) && (!can_write(beside) || !begin(dir, last))) || !can_write(dir)) {
        const char *ctx[2] = { last, dir };
        snprintf(dir, sizeof dir, "%s", old);
        if (strcmp(last, dir) && setup_mkdirs(dir) && setup_each_file(dir, no_save, NULL))
            setup_each_file(last, bring, ctx);
    }
    note(dir);
    if (strcmp(dir, old))
        setup_rmdir(old);                       /* (made just now, if it is empty) */
    return dir;
}
