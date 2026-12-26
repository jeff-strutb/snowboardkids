/* text.c: what the pages of all three front ends say of a build. */
#include <string.h>
#include "rb_int.h"

const char *rb_target_what(int game, int target)
{
    switch (target) {
    case RB_MACOS: return "An app, for macOS 12 or later, on Apple silicon and Intel.";
    case RB_IOS: return game == RB_SBK1 ? "An .ipa, for iOS and iPadOS 15 or later." : "An .ipa, for iOS and iPadOS 16 or later.";
    case RB_WINDOWS: return "A folder with the game in it, for 64-bit Windows 10 or later.";
    case RB_LINUX_X86: return "A folder with the game in it, for 64-bit PCs and the Steam Deck. It draws with Vulkan.";
    case RB_LINUX_ARM: return "A folder with the game in it, for computers and handhelds with a 64-bit ARM processor. It draws with Vulkan.";
    case RB_ANDROID_X86: return game == RB_SBK1
        ? "An .apk, for Chromebooks, tablets and emulators with Android 9 or later, a 64-bit Intel or AMD processor and Vulkan."
        : "An .apk, for Chromebooks, tablets and emulators with Android 8 or later, a 64-bit Intel or AMD processor and Vulkan.";
    default: return game == RB_SBK1 ? "An .apk, for phones and tablets with Android 9 or later, a 64-bit ARM processor and Vulkan."
                                    : "An .apk, for phones and tablets with Android 8 or later, a 64-bit ARM processor and Vulkan.";
    }
}

const char *rb_rom_what(void)
{
    return "The game's data is copyrighted, so the builder cannot include it. Provide a ROM of your cartridge, the USA's "
           "(.z64, .v64 or .n64).";
}

const char *rb_mismatch(void)
{
    return RB_PRODUCT " is made for the ROM whose MD5 it lists. A file that does not match may be another version of the "
           "game, a modified copy or a bad dump: the build may fail, or the game it makes may not work properly.";
}

const char *rb_saves_kept(int target)
{
    return target == RB_IOS || rb_is_android(target)
        ? "Your saved games are on the device, not in this file."
        : target == RB_MACOS ? "Your saved games are kept; they are in your Library, not in the app."
        : target == RB_WINDOWS ? "Your saved games are kept; they are in your AppData folder, not in the game's."
        : "Your saved games are kept; they are in ~/.local/share, not in the game's folder.";
}

void rb_ready_text(int game, int target, int is_signed, char *out, size_t n)
{
    static const char *const keys = "The arrow keys steer, X is A, Z is B, Space is Z and Return is START; a controller "
                                    "works as it is plugged in.";
    static const char *const more = " Escape, or View on a controller, opens the pause menu, where every key and button "
                                    "can be changed.";
    const char *label = game == RB_SBK2 ? "SBK 2" : "SBK";      /* (under its icon on a phone) */
    char key[2048];
    switch (target) {
    case RB_MACOS:
        snprintf(out, n, "%s%s\n\nView, Enter Full Screen (Control-Command-F) fills the screen.", keys, more);
        break;
    case RB_WINDOWS:
        snprintf(out, n, "%s%s README.txt, beside the game, lists them all.\n\nAlt+Enter switches to full screen and back.", keys, more);
        break;
    case RB_LINUX_X86: case RB_LINUX_ARM:
        if (!rb_runs_here(target)) {
            snprintf(out, n, "It is for another processor than this computer's. Copy the whole folder to the computer it is "
                             "for and start snowboardkids%s in it; install.sh puts the game in the desktop's menu there.\n\n"
                             "%s%s README.txt, beside the game, lists them all. Alt+Enter switches to full screen and back.",
                     game == RB_SBK2 ? "2" : "", keys, more);
            break;
        }
        snprintf(out, n, "%s%s README.txt, beside the game, lists them all.\n\nAlt+Enter switches to full screen and back. "
                         "Add to Applications puts the game in your desktop's menu, where Steam's Add a Non-Steam Game "
                         "finds it (on a Steam Deck, it then plays in Game Mode).", keys, more);
        break;
    case RB_IOS:
        snprintf(out, n, "%s\n\nOn the Home Screen it is called %s.", is_signed
            ? "It is signed with your Xcode signing. Install it on your iPhone or iPad from Xcode (Window, Devices and "
              "Simulators: drag it onto the device's installed apps) or with Apple Configurator."
            : "It is not signed: sign and install it yourself, for example with AltStore or Sideloadly.", label);
        break;
    default:
        rb_android_key_path(key, sizeof key);
        snprintf(out, n, "Copy it to your phone or tablet and open it there; Android asks once whether that app may "
                         "install others. Or, with a cable and Android's platform tools: adb install -r, and the file. "
                         "Among your apps it is called %s.\n\n"
                         "It is signed with a key of your own, which the builder made and keeps at\n%s\n"
                         "Keep that file. Android puts a newer build over this one only when both have the same key; "
                         "otherwise the game has to be removed first, and its saves go with it.", label, key);
    }
}
