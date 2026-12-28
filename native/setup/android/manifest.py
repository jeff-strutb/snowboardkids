#!/usr/bin/env python3
"""manifest.py: a release's Android manifest, from the game's own: the icon starts LaunchActivity, which goes on to the
game, or to the first launch's setup where the data is not there (java/com/strutb/setup).

    manifest.py IN OUT LIBRARY ACTIVITY     the game's library, and the full name of its activity
"""
import re
import sys

src, out, library, activity = sys.argv[1:]
text = open(src, encoding='utf-8').read()


def once(pattern, new):
    global text
    text, n = re.subn(pattern, lambda m: new(m) if callable(new) else new, text, flags=re.S)
    if n != 1:
        sys.exit('manifest: %s: %d of %s' % (src, n, pattern))


starts = re.search(r'<intent-filter>.*?</intent-filter>', text, re.S)
changes = re.search(r'android:configChanges="([^"]*)"', text)
if not starts or not changes:
    sys.exit('manifest: %s has no activity that the icon starts' % src)
once(r'\s*<intent-filter>.*?</intent-filter>', '')
once(r'(<activity[^>]*?)android:exported="true"', lambda m: m.group(1) + 'android:exported="false"')
once(r'\s*</application>', '''
        <meta-data android:name="setup.library" android:value="%s" />
        <meta-data android:name="setup.game" android:value="%s" />
        <activity
            android:name="com.strutb.setup.LaunchActivity"
            android:exported="true">
            %s
        </activity>
        <activity
            android:name="com.strutb.setup.SetupActivity"
            android:exported="false"
            android:process=":setup"
            android:theme="@style/Setup"
            android:screenOrientation="fullUser"
            android:resizeableActivity="true"
            android:configChanges="%s" />
    </application>''' % (library, activity, starts.group(0), changes.group(1)))
open(out, 'w', encoding='utf-8').write(text)
