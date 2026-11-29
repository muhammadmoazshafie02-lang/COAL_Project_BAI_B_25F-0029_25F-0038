; Module 17: Main Loop, Clean Exit, and Game Data

; Main setup and game loop
main:
        call    AllocFrameBuffer
        jnc     .memory_ok
        mov     dx,msg_nomem
        mov     ah,09h
        int     21h
        mov     ax,4C01h
        int     21h
.memory_ok:
        call    SetVideoMode13
        call    SetPalette
        call    BuildLevel
        call    BuildSprites
        call    InstallHandlers
        mov     ax,[fb_seg]
        mov     [draw_seg],ax
        call    BuildTileCache
        call    LoadHighScore
        call    NewGame
        call    ShowIntroScreen
        push    GS_TITLE
        call    ChangeState
.loop:  call    WaitTick
        call    SoundUpdate
        call    CheckMute
        call    StateStep
        cmp     byte [state],GS_EXIT
        jne     .loop

; Clean exit: stop sound, restore ISRs, text mode
quit:
        call    SpeakerOff
        call    RestoreHandlers
        call    SetTextMode
        mov     ax,4C00h                  ; INT 21h AH=4Ch: clean exit to DOS
        int     21h
draw_seg        dw      VGA_SEG
fb_seg          dw      0
hud_seg         dw      0
hud_key         dw      0FFFFh,0FFFFh,0FFFFh,0FFFFh,0FFFFh,0FFFFh
palette_tab     db      COL_SKIN,63,45,30
                db      COL_OUTLINE,5,5,8
old_kbd         dd      0
old_tmr         dd      0
handlers_on     db      0
kbd_e0          db      0
tick_count      dw      0
frame_tick      dw      0
frame_ticks     dw      1
chain_acc       dw      0
key_state       times 128 db 0
key_press       times 128 db 0
time_left       dw      LEVEL_TIME
clock_sub       dw      0
clock_last      dw      0
camera_x        dw      0
tile_chars      db      ".GBQMEabcdSoF"
draw_table      dw      DT_sky,      DT_ground,   DT_brick,  DT_question
                dw      DT_question, DT_empty,    DT_pipe_tl,DT_pipe_tr
                dw      DT_pipe_bl,  DT_pipe_br,  DT_stair,  DT_coin
                dw      DT_flag
sprite_chars    db      ".rRsbBywkgG"
sprite_cols     db      0,COL_HERO,4,COL_SKIN,COL_GROUND,1
                db      COL_COIN,COL_TEXT,COL_OUTLINE,COL_GRASS,COL_PIPE_HI
state           db      GS_TITLE
state_timer     dw      0
menu_sel        db      0
win_phase       db      0
die_y           dd      0
die_vy          dw      0
die_vy_old      dw      0
done_time       dw      0
bonus_pts       dw      0
state_table     dw      St_Title,St_Playing,St_Paused,St_Dying,St_LifeLost
                dw      St_WinSeq,St_LevelDone,St_GameOver,En_Nothing
enter_table     dw      En_Title,En_Nothing,En_Paused,En_Dying,En_Nothing
                dw      En_WinSeq,En_LevelDone,En_GameOver,En_Nothing
deco_tab        dw      16,112,TILE_BRICK,  32,112,TILE_Q_COIN, 48,112,TILE_BRICK
                dw      240,128,TILE_PIPE_TL, 256,128,TILE_PIPE_TR
                dw      240,144,TILE_PIPE_BL, 256,144,TILE_PIPE_BR
                dw      32,88,TILE_COIN, 280,112,TILE_COIN
t_title         db      "SUPER MARIO",0
t_sub           db      "COAL SEMESTER PROJECT",0
t_start         db      "START",0
t_exit          db      "EXIT",0
t_keys          db      "UP DOWN ENTER",0
t_paused        db      "PAUSED",0
t_resume        db      "P TO RESUME",0
t_totitle       db      "ESC FOR TITLE",0
t_world         db      "WORLD 1-1",0
t_x             db      "x",0
t_ready         db      "GET READY",0
t_complete      db      "LEVEL COMPLETE",0
t_score         db      "SCORE",0
t_coins         db      "COINS",0
t_timeleft      db      "TIME LEFT",0
t_bonus         db      "BONUS",0
t_bonusrule     db      "TIME LEFT x 50 = BONUS",0
t_enter         db      "PRESS ENTER",0
t_gameover      db      "GAME OVER",0
t_final         db      "FINAL SCORE",0
t_hiscore       db      "HI-SCORE",0
t_newhi         db      "NEW HIGH SCORE!",0
t_snd_on        db      "M SOUND ON",0
t_snd_off       db      "M SOUND OFF",0
t_by            db      "PREPARED BY:",0
t_name1         db      "MUHAMMAD MOAZ SHAFIE 25F-0029",0
t_name2         db      "SAHRISH BATOOL 25F-0038",0
t_super         db      "SUPERVISOR: HASSAN SAMI",0
msg_nomem       db      "Not enough memory for the frame buffer.",13,10,"$"
snd_ptr         dw      0
snd_timer       dw      0
snd_prio        dw      0
sound_on        db      1
snd_table       dw      snd_jump,snd_coin,snd_stomp,snd_bump,snd_break
                dw      snd_sprout,snd_powerup,snd_kick,snd_hurt,snd_1up
                dw      snd_flag,snd_fanfare,snd_death,snd_gameover
                dw      snd_menu,snd_start,snd_pause

snd_jump:       dw      1
                dw      1193182/300,1,1193182/400,1,1193182/500,1
                dw      1193182/650,1,1193182/800,1,0,0

snd_coin:       dw      2,N_B5,2,N_E6,6,0,0

snd_stomp:      dw      3,1193182/700,1,1193182/450,1,1193182/300,2,0,0

snd_bump:       dw      1,1193182/120,2,0,0

snd_break:      dw      2,1193182/200,1,1193182/150,1,1193182/260,1
                dw      1193182/110,2,0,0

snd_sprout:     dw      3,1193182/400,1,1193182/600,1,1193182/800,1
                dw      1193182/1000,1,1193182/1200,1,0,0

snd_powerup:    dw      4,N_C5,2,N_E5,2,N_G5,2,N_C6,2,N_E6,2,N_G6,4,0,0

snd_kick:       dw      3,1193182/900,1,1193182/500,1,1193182/1200,2,0,0

snd_hurt:       dw      4,1193182/900,2,1193182/700,2,1193182/500,2
                dw      1193182/350,3,0,0

snd_1up:        dw      4,N_E5,2,N_G5,2,N_E6,2,N_C6,2,N_D6,2,N_G6,4,0,0

snd_flag:       dw      5,1193182/1500,2,1193182/1300,2,1193182/1100,2
                dw      1193182/900,2,1193182/750,2,1193182/600,2
                dw      1193182/450,2,1193182/350,2,0,0

snd_fanfare:    dw      5,N_G4,2,N_C5,2,N_E5,2,N_G5,2,N_C6,2,N_E6,2
                dw      N_G6,8,SND_REST,2,N_G5,3,N_C6,12,0,0

snd_death:      dw      6,N_C6,3,N_G5,3,N_E5,3,N_C5,3,N_G4,4
                dw      1193182/100,8,0,0

snd_gameover:   dw      6,N_C5,6,N_G4,6,1193182/330,6,N_A4,6,N_G4,14,0,0

snd_menu:       dw      1,N_G5,2,0,0

snd_start:      dw      2,N_C5,2,N_G5,2,N_C6,4,0,0

snd_pause:      dw      2,N_C6,2,N_G5,3,0,0
hi_score        dd      0
hi_check        dw      0
new_hi          db      0
hi_file         db      "HISCORE.DAT",0
hero_x          dd      0
hero_y          dd      0
hero_vx         dw      0
hero_vy         dw      0
hero_vy_old     dw      0
hero_invuln     dw      0
hero_chain      dw      0
hero_prev_feet  dw      0
hero_face       db      0
hero_ground     db      0
hero_form       db      0
hero_hp         db      1
hero_jprev      db      0
hero_dead       db      0
hero_won        db      0
score           dd      0
coins           dw      0
lives           dw      START_LIVES
solid_tab       db      0,1,1,1,1,1,1,1,1,1,1,0,0
chain_tab       dw      100,200,400,500,800,1000,2000,4000,5000,8000
flag_tab        dw      5000,5000,2000,800,400,400,100
hero_spr_small  dw      SPR_MARIO_STAND,SPR_MARIO_RUN,SPR_MARIO_JUMP
hero_spr_super  dw      SPR_SUPER_STAND,SPR_SUPER_RUN,SPR_SUPER_JUMP
enemy_init      db      T_GOOMBA,ST_WAIT
                dw      192,GROUND_Y-16
                db      1,0
                db      T_KOOPA,ST_WAIT
                dw      272,GROUND_Y-16
                db      1,0
                db      T_GOOMBA,ST_WAIT
                dw      416,GROUND_Y-16
                db      1,0
                db      T_GOOMBA,ST_WAIT
                dw      544,GROUND_Y-16
                db      1,0
                db      T_KOOPA,ST_WAIT
                dw      624,GROUND_Y-16
                db      1,0
                db      T_GOOMBA,ST_WAIT
                dw      752,GROUND_Y-16
                db      1,0
ent_table       times ENT_MAX*E_SIZE db 0
hud_score       db      "SCORE",0
hud_coins       db      "COINS",0
hud_world       db      "WORLD",0
hud_level       db      "1-1",0
hud_time        db      "TIME",0
hud_lives       db      "LIVES",0
hud_x           db      "x",0
font_chars      db      " ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-:x!.#@>?=+"

font_data:
        db      000h,000h,000h,000h,000h,000h,000h,000h
        db      070h,088h,088h,0F8h,088h,088h,088h,000h
        db      0F0h,088h,088h,0F0h,088h,088h,0F0h,000h
        db      070h,088h,080h,080h,080h,088h,070h,000h
        db      0F0h,088h,088h,088h,088h,088h,0F0h,000h
        db      0F8h,080h,080h,0F0h,080h,080h,0F8h,000h
        db      0F8h,080h,080h,0F0h,080h,080h,080h,000h
        db      070h,088h,080h,0B8h,088h,088h,070h,000h
        db      088h,088h,088h,0F8h,088h,088h,088h,000h
        db      070h,020h,020h,020h,020h,020h,070h,000h
        db      038h,010h,010h,010h,010h,090h,060h,000h
        db      088h,090h,0A0h,0C0h,0A0h,090h,088h,000h
        db      080h,080h,080h,080h,080h,080h,0F8h,000h
        db      088h,0D8h,0A8h,0A8h,088h,088h,088h,000h
        db      088h,0C8h,0A8h,098h,088h,088h,088h,000h
        db      070h,088h,088h,088h,088h,088h,070h,000h
        db      0F0h,088h,088h,0F0h,080h,080h,080h,000h
        db      070h,088h,088h,088h,0A8h,090h,068h,000h
        db      0F0h,088h,088h,0F0h,0A0h,090h,088h,000h
        db      078h,080h,080h,070h,008h,008h,0F0h,000h
        db      0F8h,020h,020h,020h,020h,020h,020h,000h
        db      088h,088h,088h,088h,088h,088h,070h,000h
        db      088h,088h,088h,088h,088h,050h,020h,000h
        db      088h,088h,088h,0A8h,0A8h,0D8h,088h,000h
        db      088h,088h,050h,020h,050h,088h,088h,000h
        db      088h,088h,050h,020h,020h,020h,020h,000h
        db      0F8h,008h,010h,020h,040h,080h,0F8h,000h
        db      070h,088h,098h,0A8h,0C8h,088h,070h,000h
        db      020h,060h,020h,020h,020h,020h,070h,000h
        db      070h,088h,008h,010h,020h,040h,0F8h,000h
        db      070h,088h,008h,030h,008h,088h,070h,000h
        db      010h,030h,050h,090h,0F8h,010h,010h,000h
        db      0F8h,080h,0F0h,008h,008h,088h,070h,000h
        db      070h,080h,080h,0F0h,088h,088h,070h,000h
        db      0F8h,008h,010h,020h,040h,040h,040h,000h
        db      070h,088h,088h,070h,088h,088h,070h,000h
        db      070h,088h,088h,078h,008h,008h,070h,000h
        db      000h,000h,000h,0F8h,000h,000h,000h,000h
        db      000h,020h,020h,000h,020h,020h,000h,000h
        db      000h,000h,088h,050h,020h,050h,088h,000h
        db      020h,020h,020h,020h,020h,000h,020h,000h
        db      000h,000h,000h,000h,000h,060h,060h,000h
        db      050h,0F8h,0F8h,0F8h,070h,020h,000h,000h
        db      050h,0A8h,088h,088h,050h,020h,000h,000h
        db      080h,040h,020h,010h,020h,040h,080h,000h
        db      070h,088h,008h,010h,020h,000h,020h,000h
        db      000h,000h,0F8h,000h,0F8h,000h,000h,000h
        db      000h,020h,020h,0F8h,020h,020h,000h,000h

level_text:
        db      "............................................................"
        db      "............................................................"
        db      "........................................................F..."
        db      "........................................................F..."
        db      "..................ooo...................................F..."
        db      "........................................................F..."
        db      ".......Q.Q.M......BBB............Q..M.......BBBB....S...F..."
        db      "......................ooo.....ab........oo.........SS...F..."
        db      "...ooo........ab..............cd..................SSS...F..."
        db      "..............cd..............cd.................SSSS...S..."
        db      "GGGGGGGGGGGGGGGGGGGGGG...GGGGGGGGGGGGGGG..GGGGGGGGGGGGGGGGGG"
        db      "GGGGGGGGGGGGGGGGGGGGGG...GGGGGGGGGGGGGGG..GGGGGGGGGGGGGGGGGG"

sprite_text:
        db      "....rrrrr......."
        db      "...rrrrrrrrr...."
        db      "...bbbssbs......"
        db      "..bsbsssbsss...."
        db      "..bsbbsssbsss..."
        db      "..bbssssbbbb...."
        db      "....sssssss....."
        db      "...rrBrrrr......"
        db      "..rrrBrrBrrr...."
        db      ".rrrrBBBBrrrr..."
        db      ".ssrBwBBwBrss..."
        db      ".sssBBBBBBsss..."
        db      "..sBBBBBBBBs...."
        db      "...BBB..BBB....."
        db      "..bbb....bbb...."
        db      ".bbbb....bbbb..."
        db      "....rrrrr......."
        db      "...rrrrrrrrr...."
        db      "...bbbssbs......"
        db      "..bsbsssbsss...."
        db      "..bsbbsssbsss..."
        db      "..bbssssbbbb...."
        db      "....sssssss....."
        db      "...rrBrrrr......"
        db      "..rrrBrrBrr....."
        db      ".ssrrBBBBrrss..."
        db      ".ss.BwBBwB.ss..."
        db      "....BBBBBBBB...."
        db      "...BBBBBBBBBB..."
        db      "..bbBB....BBbb.."
        db      ".bbb.......bbb.."
        db      "bbb.........bbb."
        db      "....rrrrr......."
        db      "...rrrrrrrrr...."
        db      "...bbbssbs......"
        db      "..bsbsssbsss...."
        db      "..bsbbsssbsss..."
        db      "..bbssssbbbb...."
        db      "....sssssss....."
        db      ".ss.rrBrrrr.ss.."
        db      "ssr.rrBrrBrr.rss"
        db      "sss.rBBBBBBr.sss"
        db      "....BwBBBBwB...."
        db      "...BBBBBBBBBB..."
        db      "..BBBBBBBBBBBB.."
        db      ".bbBBB....BBBbb."
        db      "bbbb........bbbb"
        db      "bbb..........bbb"
        db      ".....bbbbbb....."
        db      "...bbbbbbbbbb..."
        db      "..bbbbbbbbbbbb.."
        db      ".bbbwwbbbbwwbbb."
        db      ".bbwwwwbbwwwwbb."
        db      "bbbwkwwbbwwkwbbb"
        db      "bbbwkwwbbwwkwbbb"
        db      "bbbbwwbbbbwwbbbb"
        db      ".bbbbbbbbbbbbbb."
        db      "..bbbbyyyybbbb.."
        db      "....yyyyyyyy...."
        db      "....yyyyyyyy...."
        db      ".....yyyyyy....."
        db      "..kkkyyyykkk...."
        db      ".kkkkk..kkkkk..."
        db      ".kkkkk..kkkkk..."
        db      "................"
        db      "................"
        db      "................"
        db      "................"
        db      "................"
        db      "................"
        db      "................"
        db      "................"
        db      "................"
        db      "................"
        db      "..bbbbbbbbbbbb.."
        db      ".bbwkbbbbbbkwbb."
        db      "bbbbbbbbbbbbbbbb"
        db      ".yyyyyyyyyyyyyy."
        db      "..kkkk....kkkk.."
        db      ".kkkkk....kkkkk."
        db      ".........GGG...."
        db      "........GGGGG..."
        db      "........GwkGGy.."
        db      "........GGGGGy.."
        db      ".........GGG...."
        db      "...ggggGGgggg..."
        db      "..gggGGGGGgggg.."
        db      "..gGGyGGGGyGgg.."
        db      "..gggGGGGGgggg.."
        db      "..yyggggggggyy.."
        db      "...yyyyyyyyyy..."
        db      "....yyyyyyyy...."
        db      "....yy....yy...."
        db      "...yyy....yyy..."
        db      "..kkkk....kkkk.."
        db      ".kkkkk....kkkkk."
        db      "................"
        db      "................"
        db      "................"
        db      "................"
        db      "......gggg......"
        db      "....gggGGggg...."
        db      "...gggGGGGggg..."
        db      "..ggGGggggGGgg.."
        db      "..gGGGggggGGGg.."
        db      "..ggggGGGGgggg.."
        db      "..yyggggggggyy.."
        db      "...yyyyyyyyyy..."
        db      "....yyyyyyyy...."
        db      "....kkkkkkkk...."
        db      "................"
        db      "................"
        db      ".....rrrrrr....."
        db      "...rrrrrrrrrr..."
        db      "..rrwwwrrrwwwrr."
        db      ".rrrwwwrrrwwwrrr"
        db      ".rrrrwrrrrrwrrrr"
        db      "rrrrrrrrrrrrrrrr"
        db      "rrrrrrrrrrrrrrrr"
        db      ".rrrrrrrrrrrrrr."
        db      "....ssssssss...."
        db      "....skssssks...."
        db      "....skssssks...."
        db      "....ssssssss...."
        db      "...ssssssssss..."
        db      "...ssssssssss..."
        db      "....bbbbbbbb...."
        db      "................"
        db      "................"
        db      "................"
        db      ".....yyyyyy....."
        db      "....yyyyyyyy...."
        db      "...yyyyyyyyyy..."
        db      "...yywyyyyyyy..."
        db      "...yywyyyyyyy..."
        db      "...yywyyyyyyy..."
        db      "...yyyyyyyyyy..."
        db      "...yyyyyyyyyy..."
        db      "...yyyyyyyyyy..."
        db      "...yyyyyyyyyy..."
        db      "....yyyyyyyy...."
        db      ".....yyyyyy....."
        db      "................"
        db      "................"
        db      "....rrrrr......."
        db      "....rrrrr......."
        db      "...rrrrrrrrr...."
        db      "...rrrrrrrrr...."
        db      "...bbbssbs......"
        db      "...bbbssbs......"
        db      "..bsbsssbsss...."
        db      "..bsbsssbsss...."
        db      "..bsbbsssbsss..."
        db      "..bsbbsssbsss..."
        db      "..bbssssbbbb...."
        db      "..bbssssbbbb...."
        db      "....sssssss....."
        db      "....sssssss....."
        db      "...rrBrrrr......"
        db      "...rrBrrrr......"
        db      "..rrrBrrBrrr...."
        db      "..rrrBrrBrrr...."
        db      ".rrrrBBBBrrrr..."
        db      ".rrrrBBBBrrrr..."
        db      ".ssrBwBBwBrss..."
        db      ".ssrBwBBwBrss..."
        db      ".sssBBBBBBsss..."
        db      ".sssBBBBBBsss..."
        db      "..sBBBBBBBBs...."
        db      "..sBBBBBBBBs...."
        db      "...BBB..BBB....."
        db      "...BBB..BBB....."
        db      "..bbb....bbb...."
        db      "..bbb....bbb...."
        db      ".bbbb....bbbb..."
        db      ".bbbb....bbbb..."
        db      "....rrrrr......."
        db      "....rrrrr......."
        db      "...rrrrrrrrr...."
        db      "...rrrrrrrrr...."
        db      "...bbbssbs......"
        db      "...bbbssbs......"
        db      "..bsbsssbsss...."
        db      "..bsbsssbsss...."
        db      "..bsbbsssbsss..."
        db      "..bsbbsssbsss..."
        db      "..bbssssbbbb...."
        db      "..bbssssbbbb...."
        db      "....sssssss....."
        db      "....sssssss....."
        db      "...rrBrrrr......"
        db      "...rrBrrrr......"
        db      "..rrrBrrBrr....."
        db      "..rrrBrrBrr....."
        db      ".ssrrBBBBrrss..."
        db      ".ssrrBBBBrrss..."
        db      ".ss.BwBBwB.ss..."
        db      ".ss.BwBBwB.ss..."
        db      "....BBBBBBBB...."
        db      "....BBBBBBBB...."
        db      "...BBBBBBBBBB..."
        db      "...BBBBBBBBBB..."
        db      "..bbBB....BBbb.."
        db      "..bbBB....BBbb.."
        db      ".bbb.......bbb.."
        db      ".bbb.......bbb.."
        db      "bbb.........bbb."
        db      "bbb.........bbb."
        db      "....rrrrr......."
        db      "....rrrrr......."
        db      "...rrrrrrrrr...."
        db      "...rrrrrrrrr...."
        db      "...bbbssbs......"
        db      "...bbbssbs......"
        db      "..bsbsssbsss...."
        db      "..bsbsssbsss...."
        db      "..bsbbsssbsss..."
        db      "..bsbbsssbsss..."
        db      "..bbssssbbbb...."
        db      "..bbssssbbbb...."
        db      "....sssssss....."
        db      "....sssssss....."
        db      ".ss.rrBrrrr.ss.."
        db      ".ss.rrBrrrr.ss.."
        db      "ssr.rrBrrBrr.rss"
        db      "ssr.rrBrrBrr.rss"
        db      "sss.rBBBBBBr.sss"
        db      "sss.rBBBBBBr.sss"
        db      "....BwBBBBwB...."
        db      "....BwBBBBwB...."
        db      "...BBBBBBBBBB..."
        db      "...BBBBBBBBBB..."
        db      "..BBBBBBBBBBBB.."
        db      "..BBBBBBBBBBBB.."
        db      ".bbBBB....BBBbb."
        db      ".bbBBB....BBBbb."
        db      "bbbb........bbbb"
        db      "bbbb........bbbb"
        db      "bbb..........bbb"
        db      "bbb..........bbb"
level_orig      equ     $                 ; RAM buffers after code (0 bytes in .COM)
level_work      equ     $+MAP_W*MAP_H
sprite_bmp      equ     level_work+MAP_W*MAP_H
tile_bmp        equ     sprite_bmp+SPRITE_BYTES
SPR_MARIO_STAND equ     sprite_bmp
SPR_MARIO_RUN   equ     sprite_bmp+256
SPR_MARIO_JUMP  equ     sprite_bmp+2*256
SPR_GOOMBA_WALK equ     sprite_bmp+3*256
SPR_GOOMBA_FLAT equ     sprite_bmp+4*256
SPR_KOOPA       equ     sprite_bmp+5*256
SPR_SHELL       equ     sprite_bmp+6*256
SPR_MUSHROOM    equ     sprite_bmp+7*256
SPR_COIN        equ     sprite_bmp+8*256
SPR_SUPER_STAND equ     sprite_bmp+9*256
SPR_SUPER_RUN   equ     sprite_bmp+9*256+512
SPR_SUPER_JUMP  equ     sprite_bmp+9*256+1024
