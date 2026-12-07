; =====================================================================
;  MARIO.ASM - Super Mario Engine (EL2003 COAL Semester Project)
;  Build : nasm -f bin mario.asm -o MARIO.COM      (run from this folder)
;  Run   : DOSBox -> MARIO
;  Keep this order: macros of Module 1 come first, and Module 17 (main
;  + data) must stay last.
;  Muhammad Moaz Shafie : Modules 8, 10-16, 18, night.asm, castle.asm
;  Sahrish Batool       : Modules 1-7, 9, 17
; =====================================================================
%include "Modules/Module_01_Constants_Macros_Entry.asm"           ; Module  1 - Sahrish Batool
%include "Modules/Module_02_Video_Pixels_Rectangles.asm"          ; Module  2 - Sahrish Batool
%include "Modules/Module_03_Level_Map_Tiles.asm"                  ; Module  3 - Sahrish Batool
%include "Modules/Module_04_Sprites.asm"                          ; Module  4 - Sahrish Batool
%include "Modules/Module_05_Frame_Buffer_Camera.asm"              ; Module  5 - Sahrish Batool
%include "Modules/Module_06_Keyboard_Timer_Interrupts.asm"        ; Module  6 - Sahrish Batool
%include "Modules/Module_07_Fixedpoint_Collision_Helpers.asm"     ; Module  7 - Sahrish Batool
%include "Modules/Module_08_Score_Coins_Lives.asm"                ; Module  8 - Muhammad Moaz Shafie
%include "Modules/Module_09_Player_Physics_Collision.asm"         ; Module  9 - Sahrish Batool
%include "Modules/Module_10_Blocks_Coins_Powerups.asm"            ; Module 10 - Muhammad Moaz Shafie
%include "Modules/Module_11_Enemies_Shells.asm"                   ; Module 11 - Muhammad Moaz Shafie
%include "Modules/Module_12_Level_Reset_Game_Rules.asm"           ; Module 12 - Muhammad Moaz Shafie
%include "Modules/Module_13_Hud_Text_Drawing.asm"                 ; Module 13 - Muhammad Moaz Shafie
%include "Modules/Module_14_Game_States_Screens.asm"              ; Module 14 - Muhammad Moaz Shafie
%include "Modules/Module_15_Sound.asm"                            ; Module 15 - Muhammad Moaz Shafie
%include "Modules/Module_16_High_Score.asm"                       ; Module 16 - Muhammad Moaz Shafie
%include "Modules/Module_18_Intro_Screen.asm"                     ; Module 18 - Muhammad Moaz Shafie
%include "Modules/night.asm"                                      ; Day/Night Theme, Sun/Clouds & Moon/Stars
%include "Modules/castle.asm"                                     ; End-of-Level Castle & Walk-In Sequence
%include "Modules/Module_17_Main_Program_Data.asm"                ; Module 17 - Sahrish Batool
