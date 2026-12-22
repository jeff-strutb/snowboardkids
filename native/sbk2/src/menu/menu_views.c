/* The views of the menu screens that show models: one that fills the screen, or
 * one for each player, with the lens, the light and the fog they share. */
#include "sbk2.h"

extern LightSource menu_lamp; /* the menus' lamp */
extern u8 menu_ambient[8]; /* the light that is everywhere */

/*
 * @routine 80027CA0 MenuViewFullScreen
 * WHAT IT DOES: Sets up a view that fills the screen.
 * HOW: Lists it at its depth, then sets its size, its window, its lens, its fog, its eye 0x20 back, no fade, and one lamp.
 * Entry: the view, its number, its depth, 0 for one that clears what is behind it. Exit: nothing.
 */
void MenuViewFullScreen(View *view, u8 id, u8 depth, u8 over) {
    Xform eye;

    if (over == 0) {
        ViewAdd(view, NULL, id, depth, 1);
    } else {
        ViewAdd(view, NULL, id, depth, 0);
    }
    ViewSetScale(view, 1.0f, 1.0f);
    ViewSetGroup(view, id + 1);
    ViewSetPlace(view, 0, 0, -152, -112, 151, 111);
    ViewSetLens(view, 50.0f, 4.0f / 3.0f, 10.0f, 4000.0f);
    ViewGroupSetFog(view->group, 980, 998, 100, 100, 100);
    XformOrbit(&eye, 0, 0, 0x200000, 0, 0, 0);
    ViewGroupSetCamera(view->group, &eye);
    ViewSetFadeColour(view, 0, 0, 0);
    ViewFade(view, 0, 0);
    ViewGroupSetLights(view->group, 1, &menu_lamp, menu_ambient);
}

/*
 * @routine 80027E04 MenuViewsHalves
 * WHAT IT DOES: Sets up the views of two players, one above the other.
 * HOW: Lists one for each player with the fog, eye and lamp of MenuViewFullScreen, then gives the first two half the screen's height each.
 * Entry: the views in a row, the first one's number, their depth, 0 for ones that clear what is behind them. Exit: nothing.
 */
void MenuViewsHalves(View *views, u8 id, u8 depth, u8 over) {
    Xform eye;
    View *first;
    s32 i;

    first = views;
    for (i = 0; i < session->players; i++) {
        if (over == 0) {
            ViewAdd(views, NULL, id + i, depth, 1);
        } else {
            ViewAdd(views, NULL, id + i, depth, 0);
        }
        ViewSetGroup(views, id + i + 1);
        XformOrbit(&eye, 0, 0, 0x200000, 0, 0, 0);
        ViewGroupSetCamera(views->group, &eye);
        ViewGroupSetLights(id + i + 1, 1, &menu_lamp, menu_ambient);
        ViewGroupSetFog(id + i + 1, 995, 999, 100, 100, 100);
        ViewSetFadeColour(views, 0, 0, 0);
        ViewFade(views, 0, 0);
        views++;
    }
    ViewSetPlace(first, 0, -53, -160, -52, 160, 52);
    ViewSetScale(first, 1.0f, 0.5f);
    ViewSetLens(first++, 50.0f, 8.0f / 3.0f, 20.0f, 3000.0f);
    ViewSetPlace(first, 0, 53, -160, -52, 160, 52);
    ViewSetScale(first, 1.0f, 0.5f);
    ViewSetLens(first, 50.0f, 8.0f / 3.0f, 20.0f, 3000.0f);
}

/*
 * @routine 80028074 MenuViewsQuarters
 * WHAT IT DOES: Sets up the views of three or four players, a quarter of the screen each.
 * HOW: Lists them as MenuViewsHalves does, then gives them the corners: left above, left below, right above, right below.
 * Entry: the views in a row, the first one's number, their depth, 0 for ones that clear what is behind them. Exit: nothing.
 */
void MenuViewsQuarters(View *views, u8 id, u8 depth, u8 over) {
    Xform eye;
    View *first;
    s32 i;

    first = views;
    for (i = 0; i < session->players; i++) {
        if (over == 0) {
            ViewAdd(views, NULL, id + i, depth, 1);
        } else {
            ViewAdd(views, NULL, id + i, depth, 0);
        }
        ViewSetGroup(views, id + i + 1);
        XformOrbit(&eye, 0, 0, 0x200000, 0, 0, 0);
        ViewGroupSetCamera(views->group, &eye);
        ViewGroupSetLights(id + i + 1, 1, &menu_lamp, menu_ambient);
        ViewGroupSetFog(id + i + 1, 995, 999, 100, 100, 100);
        ViewSetFadeColour(views, 0, 0, 0);
        ViewFade(views, 0, 0);
        views++;
    }
    switch (session->players) {
    case 3:
        ViewSetPlace(first, -73, -53, -72, -52, 72, 52);
        ViewSetScale(first, 0.5f, 0.5f);
        ViewSetLens(first++, 70.0f, 4.0f / 3.0f, 20.0f, 3000.0f);
        ViewSetPlace(first, -73, 53, -72, -52, 72, 52);
        ViewSetScale(first, 0.5f, 0.5f);
        ViewSetLens(first++, 70.0f, 4.0f / 3.0f, 20.0f, 3000.0f);
        ViewSetPlace(first, 73, -53, -72, -52, 72, 52);
        ViewSetScale(first, 0.5f, 0.5f);
        ViewSetLens(first, 70.0f, 4.0f / 3.0f, 20.0f, 3000.0f);
        break;
    case 4:
        ViewSetPlace(first, -73, -53, -72, -52, 72, 52);
        ViewSetScale(first, 0.5f, 0.5f);
        ViewSetLens(first++, 70.0f, 4.0f / 3.0f, 20.0f, 3000.0f);
        ViewSetPlace(first, -73, 53, -72, -52, 72, 52);
        ViewSetScale(first, 0.5f, 0.5f);
        ViewSetLens(first++, 70.0f, 4.0f / 3.0f, 20.0f, 3000.0f);
        ViewSetPlace(first, 73, -53, -72, -52, 72, 52);
        ViewSetScale(first, 0.5f, 0.5f);
        ViewSetLens(first++, 70.0f, 4.0f / 3.0f, 20.0f, 3000.0f);
        ViewSetPlace(first, 73, 53, -72, -52, 72, 52);
        ViewSetScale(first, 0.5f, 0.5f);
        ViewSetLens(first, 70.0f, 4.0f / 3.0f, 20.0f, 3000.0f);
        break;
    }
}
