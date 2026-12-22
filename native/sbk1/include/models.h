/* models.h: the models' drawing lists the game calls by name, and the palettes of
 * its own it draws with. The build makes them (convert/models.c); each points into
 * the pack. (The tables of lists, rider_hips_dls and the like, are ordinary data
 * whose pointers the build resolves; the files that use them declare them.) */
#ifndef MODELS_H
#define MODELS_H

/* reward_stand_model_file */
CONVERTED Gfx *copper_stand_dl;             /* the reward stand with the copper cup and pass */
CONVERTED Gfx *silver_stand_dl;             /* the reward stand with the silver cup and pass */
CONVERTED Gfx *gold_stand_dl;               /* the reward stand with the golden cup and pass */

/* course_things_model_file */
CONVERTED Gfx *lift_seat_dl;                /* the seat of the lift that takes a rider up on every course but 8 */
CONVERTED Gfx *gate_stand_dl;               /* the stand of the lift gate */
CONVERTED Gfx *gate_arm_dl;                 /* its arm */
CONVERTED Gfx *gate_lamp_red_dl;            /* its lamp red */
CONVERTED Gfx *gate_lamp_green_dl;          /* its lamp green */
CONVERTED Gfx *snowman_dl;                  /* a snowman */
CONVERTED Gfx *penguin_dl;                  /* the penguin that walks to and fro */
CONVERTED Gfx *fan_frame_dl;                /* the frame of the fan on a board */
CONVERTED Gfx *fan_blades_dl;               /* its blades */
CONVERTED Gfx *parachute_dl;                /* the parachute over a rider */
CONVERTED Gfx *pan_dl;                      /* the pan that falls on a head */
CONVERTED Gfx *helicopter_body_dl;          /* the helicopter without its rotor */
CONVERTED Gfx *helicopter_rotor_dl;         /* its rotor */
CONVERTED Gfx *lift_basket_dl;              /* the basket on a rope that does so on course 8 */
CONVERTED Gfx *back_paddle_dl;              /* a red plate on a stick at a rider's back; not known to be drawn */
CONVERTED Gfx *bomb_blast_dl;               /* the ball of fire of a bomb */
CONVERTED Gfx *ice_block_dl;                /* the block of ice around a rider */
CONVERTED Gfx *shot_box_dl;                 /* the red post and point inside a shot box */
CONVERTED Gfx *item_box_dl;                 /* the blue post and point inside an item box */

/* title_scenery_model_file */
CONVERTED Gfx *title_slope_dl;              /* the slope behind the title */
CONVERTED Gfx *title_sky_dl;                /* the sky behind the title */

/* course_9_model_file */
CONVERTED Gfx *course_9_dl;                 /* all of course 9 that stands still */
CONVERTED Gfx *course_9_sky_dl;             /* the sky of course 9; the reward scene shows it too */

/* course_7_model_file */
CONVERTED Gfx *course_7_dl;                 /* all of course 7 that stands still */
CONVERTED Gfx *course_7_sky_dl;             /* the sky of course 7 */

/* course_8_model_file */
CONVERTED Gfx *course_8_dl;                 /* all of course 8 that stands still */
CONVERTED Gfx *course_8_sky_dl;             /* the sky of course 8 */

/* course_2_model_file */
CONVERTED Gfx *course_2_dl;                 /* all of course 2 that stands still */
CONVERTED Gfx *course_2_sky_dl;             /* the sky of course 2 */

/* course_0_model_file */
CONVERTED Gfx *course_0_dl;                 /* all of course 0 that stands still */
CONVERTED Gfx *course_0_sky_dl;             /* the sky of course 0 */
CONVERTED Gfx *course_0_clouds_dl;          /* the clouds in the sky of course 0 */

/* course_1_model_file */
CONVERTED Gfx *course_1_dl;                 /* all of course 1 that stands still */
CONVERTED Gfx *course_1_sky_dl;             /* the sky of course 1 */

/* course_3_model_file */
CONVERTED Gfx *course_3_dl;                 /* all of course 3 that stands still */
CONVERTED Gfx *course_3_sky_dl;             /* the sky of course 3 */

/* course_6_model_file */
CONVERTED Gfx *course_6_dl;                 /* all of course 6 that stands still */
CONVERTED Gfx *course_6_sky_dl;             /* the sky of course 6 */

/* course_4_model_file */
CONVERTED Gfx *course_4_dl;                 /* all of course 4 that stands still */
CONVERTED Gfx *course_4_sky_dl;             /* the sky of course 4 */
CONVERTED Gfx *carousel_dl;                 /* the merry-go-round without its horses */
CONVERTED Gfx *carousel_first_horses_dl;    /* the half of its horses that is drawn first */
CONVERTED Gfx *carousel_second_horses_dl;   /* the other half; up when the first are down */
CONVERTED Gfx *bumper_dl;                   /* the spinning thing that throws riders back */
CONVERTED Gfx *big_wheel_dl;                /* the big wheel */
CONVERTED Gfx *big_wheel_stand_dl;          /* the stand of the big wheel */
CONVERTED Gfx *tipping_disc_dl;             /* the ride with cabins on a disc that spins and tips */
CONVERTED Gfx *tipping_disc_pole_dl;        /* the pole under it */

/* course_5_model_file */
CONVERTED Gfx *course_5_dl;                 /* all of course 5 that stands still */
CONVERTED Gfx *course_5_sky_dl;             /* the sky of course 5 */
CONVERTED Gfx *course_5_suns_dl;            /* three pale discs in the sky of course 5 */

CONVERTED SbkPalette *dark_palette;                /* 16 of one colour, nearly black */
CONVERTED SbkPalette *white_palette;               /* 16 of white, for a sprite's shape alone */
CONVERTED const SbkImage *white_texture;           /* white, 16 by 8 and one column and row more */

#endif
