/* host_ios.h: what the parts of the iOS host ask of one another. All of it is called on the
 * main thread. */
#ifndef SBK_HOST_IOS_H
#define SBK_HOST_IOS_H

/* host_ios_sound.m */
void host_ios_sound_shown(int shown);   /* the program is on the screen: its sound may be heard */
void host_ios_sound_step(void);         /* now and then: the sound brought back when it can be */

/* host_ios_pads.m */
void host_ios_pads_open(void);
void host_ios_pads_close(void);         /* the motors stopped, the phone's own too */
void host_ios_body_rests(void);         /* the phone's motor stopped, its engine let go */

/* render/metal/rdr_metal.m: returns when the GPU has finished every picture it was given */
void rdr_metal_rests(void);

#endif
