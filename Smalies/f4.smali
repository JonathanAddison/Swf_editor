# classes3.dex

.class public final synthetic Lf4;
.super Ljava/lang/Object;
.source "SourceFile"

# interfaces
.implements Ljava/lang/Runnable;


# instance fields
.field public final synthetic a:I

.field public final synthetic d:Ljava/lang/Object;

.field public final synthetic g:Ljava/lang/Object;


# direct methods
.method public synthetic constructor <init>(ILjava/lang/Object;Ljava/lang/Object;)V
    .registers 4

    .line 3
    iput p1, p0, Lf4;->a:I

    iput-object p2, p0, Lf4;->d:Ljava/lang/Object;

    iput-object p3, p0, Lf4;->g:Ljava/lang/Object;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public synthetic constructor <init>(Lbw;Lcom/google/common/util/concurrent/ListenableFuture;I)V
    .registers 4

    .line 2
    const/4 p3, 0x3

    iput p3, p0, Lf4;->a:I

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lf4;->d:Ljava/lang/Object;

    iput-object p2, p0, Lf4;->g:Ljava/lang/Object;

    return-void
.end method

.method public synthetic constructor <init>(Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;Landroid/content/Context;)V
    .registers 4

    .line 4
    const/16 v0, 0x15

    iput v0, p0, Lf4;->a:I

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lf4;->g:Ljava/lang/Object;

    iput-object p2, p0, Lf4;->d:Ljava/lang/Object;

    return-void
.end method

.method public synthetic constructor <init>(Ljava/lang/Process;Le5;Lwu0;I)V
    .registers 5

    .line 5
    const/4 p2, 0x1

    iput p2, p0, Lf4;->a:I

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lf4;->d:Ljava/lang/Object;

    iput-object p3, p0, Lf4;->g:Ljava/lang/Object;

    return-void
.end method

.method public synthetic constructor <init>(Lzt1;Ljava/net/Socket;Ljavax/net/ssl/SSLSocket;)V
    .registers 4

    .line 1
    const/16 p1, 0x19

    iput p1, p0, Lf4;->a:I

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p2, p0, Lf4;->d:Ljava/lang/Object;

    iput-object p3, p0, Lf4;->g:Ljava/lang/Object;

    return-void
.end method


# virtual methods
.method public final run()V
    .registers 12

    .line 1
    iget v0, p0, Lf4;->a:I

    .line 3
    const/4 v1, 0x2

    .line 4
    const/16 v2, 0x2000

    .line 6
    const/4 v3, -0x1

    .line 7
    const-wide/16 v4, 0x0

    .line 9
    const/4 v6, 0x1

    .line 10
    const/4 v7, 0x0

    .line 11
    const/4 v8, 0x0

    .line 12
    packed-switch v0, :pswitch_data_596

    .line 15
    iget-object v0, p0, Lf4;->d:Ljava/lang/Object;

    .line 17
    check-cast v0, Ltn2;

    .line 19
    iget-object p0, p0, Lf4;->g:Ljava/lang/Object;

    .line 21
    check-cast p0, Lc52;

    .line 23
    iget-object p0, p0, Lc52;->a:Ljava/lang/Object;

    .line 25
    check-cast p0, Luu0;

    .line 27
    invoke-virtual {v0, p0}, Ltn2;->g(Luu0;)V

    .line 30
    return-void

    .line 31
    :pswitch_1e  #0x1c
    iget-object v0, p0, Lf4;->d:Ljava/lang/Object;

    .line 33
    check-cast v0, Loc4;

    .line 35
    iget-object p0, p0, Lf4;->g:Ljava/lang/Object;

    .line 37
    check-cast p0, Landroid/graphics/Typeface;

    .line 39
    invoke-virtual {v0, p0}, Loc4;->p(Landroid/graphics/Typeface;)V

    .line 42
    return-void

    .line 43
    :pswitch_2a  #0x1b
    iget-object v0, p0, Lf4;->d:Ljava/lang/Object;

    .line 45
    check-cast v0, Le72;

    .line 47
    iget-object p0, p0, Lf4;->g:Ljava/lang/Object;

    .line 49
    check-cast p0, Ljava/util/concurrent/CountDownLatch;

    .line 51
    :try_start_32
    iget-object v0, v0, Le72;->h:Lf3;

    .line 53
    sget-object v1, Laz1;->HIGHEST:Laz1;

    .line 55
    iget-object v0, v0, Lf3;->g:Ljava/lang/Object;

    .line 57
    check-cast v0, Lvk;

    .line 59
    invoke-virtual {v0, v1}, Lvk;->b(Laz1;)Lvk;

    .line 62
    move-result-object v0

    .line 63
    invoke-static {}, Lmy2;->a()Lmy2;

    .line 66
    move-result-object v1

    .line 67
    iget-object v1, v1, Lmy2;->d:Lcj3;

    .line 69
    invoke-virtual {v1, v0, v6}, Lcj3;->c(Lvk;I)V
    :try_end_47
    .catch Ljava/lang/Exception; {:try_start_32 .. :try_end_47} :catch_47

    .line 72
    :catch_47
    invoke-virtual {p0}, Ljava/util/concurrent/CountDownLatch;->countDown()V

    .line 75
    return-void

    .line 76
    :pswitch_4b  #0x1a
    iget-object v0, p0, Lf4;->d:Ljava/lang/Object;

    .line 78
    check-cast v0, Lpz1;

    .line 80
    iget-object p0, p0, Lf4;->g:Ljava/lang/Object;

    .line 82
    check-cast p0, Lia3;

    .line 84
    iget-object v1, v0, Lpz1;->k:Ljava/lang/Object;

    .line 86
    monitor-enter v1

    .line 87
    :try_start_56
    iget-object v0, v0, Lpz1;->j:Ljava/util/ArrayList;

    .line 89
    invoke-virtual {v0}, Ljava/util/ArrayList;->size()I

    .line 92
    move-result v2

    .line 93
    move v3, v8

    .line 94
    :goto_5d
    if-ge v3, v2, :cond_6d

    .line 96
    invoke-virtual {v0, v3}, Ljava/util/ArrayList;->get(I)Ljava/lang/Object;

    .line 99
    move-result-object v4

    .line 100
    add-int/lit8 v3, v3, 0x1

    .line 102
    check-cast v4, Lel0;

    .line 104
    invoke-interface {v4, p0, v8}, Lel0;->c(Lia3;Z)V

    .line 107
    goto :goto_5d

    .line 108
    :catchall_6b
    move-exception p0

    .line 109
    goto :goto_6f

    .line 110
    :cond_6d
    monitor-exit v1

    .line 111
    return-void

    .line 112
    :goto_6f
    monitor-exit v1
    :try_end_70
    .catchall {:try_start_56 .. :try_end_70} :catchall_6b

    .line 113
    throw p0

    .line 114
    :pswitch_71  #0x19
    iget-object v0, p0, Lf4;->d:Ljava/lang/Object;

    .line 116
    check-cast v0, Ljava/net/Socket;

    .line 118
    iget-object p0, p0, Lf4;->g:Ljava/lang/Object;

    .line 120
    check-cast p0, Ljavax/net/ssl/SSLSocket;

    .line 122
    invoke-static {v0, p0}, Lzt1;->j(Ljava/net/Socket;Ljava/net/Socket;)V

    .line 125
    return-void

    .line 126
    :pswitch_7d  #0x18
    iget-object v0, p0, Lf4;->d:Ljava/lang/Object;

    .line 128
    check-cast v0, Lzt1;

    .line 130
    iget-object p0, p0, Lf4;->g:Ljava/lang/Object;

    .line 132
    check-cast p0, Ljava/net/Socket;

    .line 134
    invoke-virtual {p0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 137
    iget-object v1, v0, Lzt1;->a:Lut1;

    .line 139
    iget-object v1, v1, Lut1;->a:Ljava/util/ArrayList;

    .line 141
    :try_start_8c
    iget-object v2, v0, Lzt1;->r:Ljava/util/concurrent/atomic/AtomicInteger;

    .line 143
    invoke-virtual {v2}, Ljava/util/concurrent/atomic/AtomicInteger;->getAndIncrement()I

    .line 146
    move-result v2

    .line 147
    invoke-virtual {v1}, Ljava/util/ArrayList;->size()I

    .line 150
    move-result v3

    .line 151
    invoke-static {v2, v3}, Ljava/lang/Math;->floorMod(II)I

    .line 154
    move-result v2

    .line 155
    invoke-virtual {v1}, Ljava/util/ArrayList;->size()I

    .line 158
    move-result v3

    .line 159
    move-object v4, v7

    .line 160
    :goto_9f
    if-ge v8, v3, :cond_b9

    .line 162
    add-int v5, v2, v8

    .line 164
    invoke-virtual {v1}, Ljava/util/ArrayList;->size()I

    .line 167
    move-result v9

    .line 168
    rem-int/2addr v5, v9

    .line 169
    invoke-virtual {v1, v5}, Ljava/util/ArrayList;->get(I)Ljava/lang/Object;

    .line 172
    move-result-object v5

    .line 173
    check-cast v5, Lkt1;
    :try_end_ae
    .catch Ljava/lang/Exception; {:try_start_8c .. :try_end_ae} :catch_ef
    .catchall {:try_start_8c .. :try_end_ae} :catchall_b3

    .line 175
    :try_start_ae
    invoke-virtual {v0, v5}, Lzt1;->f(Lkt1;)Ljavax/net/ssl/SSLSocket;

    .line 178
    move-result-object v7
    :try_end_b2
    .catch Ljava/lang/Exception; {:try_start_ae .. :try_end_b2} :catch_b5
    .catchall {:try_start_ae .. :try_end_b2} :catchall_b3

    .line 179
    goto :goto_b9

    .line 180
    :catchall_b3
    move-exception v1

    .line 181
    goto :goto_e6

    .line 182
    :catch_b5
    move-exception v4

    .line 183
    add-int/lit8 v8, v8, 0x1

    .line 185
    goto :goto_9f

    .line 186
    :cond_b9
    :goto_b9
    if-nez v7, :cond_c6

    .line 188
    if-eqz v4, :cond_be

    .line 190
    goto :goto_c5

    .line 191
    :cond_be
    :try_start_be
    new-instance v4, Ljava/lang/IllegalStateException;

    .line 193
    const-string v1, "No stunnel target"

    .line 195
    invoke-direct {v4, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    .line 198
    :goto_c5
    throw v4

    .line 199
    :cond_c6
    iget-object v1, v0, Lzt1;->t:Ljava/util/Set;

    .line 201
    invoke-virtual {v1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 204
    invoke-interface {v1, v7}, Ljava/util/Collection;->add(Ljava/lang/Object;)Z

    .line 207
    iget-object v1, v0, Lzt1;->v:Ljava/util/concurrent/ExecutorService;

    .line 209
    new-instance v2, Lf4;

    .line 211
    invoke-direct {v2, v0, p0, v7}, Lf4;-><init>(Lzt1;Ljava/net/Socket;Ljavax/net/ssl/SSLSocket;)V

    .line 214
    invoke-interface {v1, v2}, Ljava/util/concurrent/ExecutorService;->submit(Ljava/lang/Runnable;)Ljava/util/concurrent/Future;

    .line 217
    move-result-object v1

    .line 218
    invoke-static {v7, p0}, Lzt1;->j(Ljava/net/Socket;Ljava/net/Socket;)V

    .line 221
    invoke-interface {v1, v6}, Ljava/util/concurrent/Future;->cancel(Z)Z
    :try_end_df
    .catch Ljava/lang/Exception; {:try_start_be .. :try_end_df} :catch_ef
    .catchall {:try_start_be .. :try_end_df} :catchall_b3

    .line 224
    invoke-virtual {v0, p0}, Lzt1;->a(Ljava/net/Socket;)V

    .line 227
    :goto_e2
    invoke-virtual {v0, v7}, Lzt1;->a(Ljava/net/Socket;)V

    .line 230
    goto :goto_f5

    .line 231
    :goto_e6
    invoke-virtual {v0, p0}, Lzt1;->a(Ljava/net/Socket;)V

    .line 234
    if-eqz v7, :cond_ee

    .line 236
    invoke-virtual {v0, v7}, Lzt1;->a(Ljava/net/Socket;)V

    .line 239
    :cond_ee
    throw v1

    .line 240
    :catch_ef
    invoke-virtual {v0, p0}, Lzt1;->a(Ljava/net/Socket;)V

    .line 243
    if-eqz v7, :cond_f5

    .line 245
    goto :goto_e2

    .line 246
    :cond_f5
    :goto_f5
    return-void

    .line 247
    :pswitch_f6  #0x17
    iget-object v0, p0, Lf4;->d:Ljava/lang/Object;

    .line 249
    check-cast v0, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;

    .line 251
    iget-object p0, p0, Lf4;->g:Ljava/lang/Object;

    .line 253
    check-cast p0, Lga2;

    .line 255
    iget-boolean p0, p0, Lga2;->a:Z

    .line 257
    const-string v1, "SMD"

    .line 259
    iget-object v2, v0, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->w0:Ljava/lang/String;

    .line 261
    if-nez v2, :cond_108

    .line 263
    goto/16 :goto_1a5

    .line 265
    :cond_108
    invoke-virtual {v0}, Landroid/app/Activity;->isFinishing()Z

    .line 268
    move-result v3

    .line 269
    if-nez v3, :cond_1a2

    .line 271
    invoke-virtual {v0}, Landroid/app/Activity;->isDestroyed()Z

    .line 274
    move-result v3

    .line 275
    if-eqz v3, :cond_116

    .line 277
    goto/16 :goto_1a2

    .line 279
    :cond_116
    const-string v3, "smdPendingSettled"

    .line 281
    new-instance v6, Ljava/lang/StringBuilder;

    .line 283
    const-string v9, "success="

    .line 285
    invoke-direct {v6, v9}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    .line 288
    invoke-virtual {v6, p0}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    .line 291
    const-string v9, " → resume queued action"

    .line 293
    invoke-virtual {v6, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 296
    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    .line 299
    move-result-object v6

    .line 300
    invoke-virtual {v0, v2, v3, v1, v6}, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->u1(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 303
    invoke-virtual {v0}, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->s0()V

    .line 306
    if-eqz p0, :cond_158

    .line 308
    sget-object v3, Lz60;->g:Lcom/google/android/gms/ads/interstitial/InterstitialAd;

    .line 310
    if-eqz v3, :cond_158

    .line 312
    sget-wide v9, Lz60;->r:J

    .line 314
    cmp-long v3, v9, v4

    .line 316
    if-gtz v3, :cond_13e

    .line 318
    goto :goto_158

    .line 319
    :cond_13e
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    .line 322
    move-result-wide v3

    .line 323
    sget-wide v5, Lz60;->r:J

    .line 325
    sub-long/2addr v3, v5

    .line 326
    const-wide/32 v5, 0x360420

    .line 329
    cmp-long v3, v3, v5

    .line 331
    if-gez v3, :cond_158

    .line 333
    invoke-static {}, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->a1()Z

    .line 336
    move-result v3

    .line 337
    if-eqz v3, :cond_158

    .line 339
    iput-object v2, v0, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->x0:Ljava/lang/String;

    .line 341
    invoke-virtual {v0, v8, v2}, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->u2(ILjava/lang/String;)V

    .line 344
    goto :goto_1a5

    .line 345
    :cond_158
    :goto_158
    if-eqz p0, :cond_19c

    .line 347
    invoke-static {}, Lz60;->n()Z

    .line 350
    move-result p0

    .line 351
    if-eqz p0, :cond_19c

    .line 353
    invoke-virtual {v0, v2}, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->S2(Ljava/lang/String;)Z

    .line 356
    move-result p0

    .line 357
    if-eqz p0, :cond_169

    .line 359
    iput-object v2, v0, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->x0:Ljava/lang/String;

    .line 361
    goto :goto_1a5

    .line 362
    :cond_169
    invoke-virtual {v0}, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->n2()Z

    .line 365
    move-result p0

    .line 366
    if-eqz p0, :cond_19c

    .line 368
    const-string p0, "smdPendingSettledKeepEligibility"

    .line 370
    const-string v3, "loaded but soft show-gate miss → continue, keep scenario/hold/cache"

    .line 372
    invoke-virtual {v0, v2, p0, v1, v3}, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->u1(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 375
    iput-object v7, v0, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->x0:Ljava/lang/String;

    .line 377
    iget-object p0, v0, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->b0:Ljava/lang/String;

    .line 379
    invoke-static {p0}, Lz60;->g(Ljava/lang/String;)V

    .line 382
    invoke-virtual {v0}, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->f1()Z

    .line 385
    move-result p0

    .line 386
    if-nez p0, :cond_198

    .line 388
    invoke-virtual {v0}, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->g1()Z

    .line 391
    move-result p0

    .line 392
    if-nez p0, :cond_198

    .line 394
    invoke-static {v0}, Ld30;->d(Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;)Ljava/lang/Object;

    .line 397
    move-result-object p0

    .line 398
    sget-object v1, Ljava/lang/Boolean;->TRUE:Ljava/lang/Boolean;

    .line 400
    invoke-static {p0, v1}, Lq51;->c(Ljava/lang/Object;Ljava/lang/Object;)Z

    .line 403
    move-result p0

    .line 404
    if-eqz p0, :cond_198

    .line 406
    invoke-virtual {v0}, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->z0()V

    .line 409
    :cond_198
    invoke-virtual {v0, v2, v8}, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->G0(Ljava/lang/String;Z)V

    .line 412
    goto :goto_1a5

    .line 413
    :cond_19c
    iput-object v7, v0, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->x0:Ljava/lang/String;

    .line 415
    invoke-virtual {v0, v2}, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->w0(Ljava/lang/String;)V

    .line 418
    goto :goto_1a5

    .line 419
    :cond_1a2
    :goto_1a2
    invoke-virtual {v0}, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->s0()V

    .line 422
    :goto_1a5
    return-void

    .line 423
    :pswitch_1a6  #0x16
    iget-object v0, p0, Lf4;->d:Ljava/lang/Object;

    .line 425
    check-cast v0, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;

    .line 427
    iget-object p0, p0, Lf4;->g:Ljava/lang/Object;

    .line 429
    check-cast p0, Lwt;

    .line 431
    iput-object v7, v0, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->X1:Lf4;

    .line 433
    sget-object v1, Lmz1;->x:Lmz1;

    .line 435
    iget-object v1, v1, Lmz1;->u:Ldc1;

    .line 437
    iget-object v1, v1, Ldc1;->y:Lrb1;

    .line 439
    sget-object v2, Lrb1;->STARTED:Lrb1;

    .line 441
    invoke-virtual {v1, v2}, Lrb1;->isAtLeast(Lrb1;)Z

    .line 444
    move-result v1

    .line 445
    if-eqz v1, :cond_1c0

    .line 447
    goto/16 :goto_23b

    .line 449
    :cond_1c0
    invoke-virtual {v0, p0}, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->m1(Lwt;)Z

    .line 452
    move-result p0

    .line 453
    if-nez p0, :cond_1c8

    .line 455
    goto/16 :goto_23b

    .line 457
    :cond_1c8
    invoke-virtual {v0}, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->P0()Z

    .line 460
    move-result p0

    .line 461
    if-nez p0, :cond_23b

    .line 463
    invoke-virtual {v0}, Landroid/app/Activity;->isChangingConfigurations()Z

    .line 466
    move-result p0

    .line 467
    if-eqz p0, :cond_1d5

    .line 469
    goto :goto_23b

    .line 470
    :cond_1d5
    invoke-virtual {v0}, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->d1()Z

    .line 473
    move-result p0

    .line 474
    if-nez p0, :cond_1dc

    .line 476
    goto :goto_23b

    .line 477
    :cond_1dc
    invoke-virtual {v0}, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->h0()V

    .line 480
    iget-object p0, v0, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->c1:Lwt;

    .line 482
    if-eqz p0, :cond_1e6

    .line 484
    invoke-virtual {v0, p0}, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->J0(Lwt;)V

    .line 487
    :cond_1e6
    invoke-virtual {v0}, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->q0()V

    .line 490
    invoke-virtual {v0}, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->r0()V

    .line 493
    invoke-virtual {v0}, Landroid/content/Context;->getApplicationContext()Landroid/content/Context;

    .line 496
    move-result-object p0

    .line 497
    const v1, 0x7f1301e8

    .line 500
    invoke-virtual {v0, v1}, Landroid/content/Context;->getString(I)Ljava/lang/String;

    .line 503
    move-result-object v1

    .line 504
    invoke-static {p0, v1, v6}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    .line 507
    move-result-object p0

    .line 508
    invoke-virtual {p0}, Landroid/widget/Toast;->show()V

    .line 511
    :try_start_1fe
    invoke-virtual {v0}, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->b0()V

    .line 514
    iget-object p0, v0, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->C2:Ljava/lang/Object;

    .line 516
    monitor-enter p0
    :try_end_204
    .catch Ljava/lang/Exception; {:try_start_1fe .. :try_end_204} :catch_22d

    .line 517
    :try_start_204
    sget-object v1, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity$c;->NONE:Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity$c;

    .line 519
    iput-object v1, v0, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->A2:Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity$c;

    .line 521
    iput-boolean v8, v0, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->B2:Z
    :try_end_20a
    .catchall {:try_start_204 .. :try_end_20a} :catchall_22f

    .line 523
    :try_start_20a
    monitor-exit p0

    .line 524
    iput-boolean v8, v0, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->y2:Z

    .line 526
    iput-wide v4, v0, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->l2:J

    .line 528
    iput-boolean v8, v0, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->P2:Z

    .line 530
    iput-boolean v8, v0, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->L1:Z

    .line 532
    iget-object p0, v0, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->I2:Landroid/app/Dialog;

    .line 534
    invoke-static {p0}, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->B0(Landroid/app/Dialog;)V

    .line 537
    iput-object v7, v0, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->I2:Landroid/app/Dialog;

    .line 539
    invoke-virtual {v0}, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->C0()V

    .line 542
    iput-object v7, v0, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->J1:Lcom/jimbovpn/jimbo2023/app/dto/LocationModel;

    .line 544
    iput v3, v0, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->K1:I

    .line 546
    iput-object v7, v0, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->R0:Lav1;

    .line 548
    iput-boolean v8, v0, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->u0:Z

    .line 550
    sget-object p0, Lcom/jimbovpn/jimbo2023/app/dto/newmodels/ConnectStage;->DIRECT_SELECTED:Lcom/jimbovpn/jimbo2023/app/dto/newmodels/ConnectStage;

    .line 552
    iput-object p0, v0, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->r1:Lcom/jimbovpn/jimbo2023/app/dto/newmodels/ConnectStage;

    .line 554
    invoke-virtual {v0, v8}, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->n0(Z)V

    .line 557
    goto :goto_23b

    .line 558
    :catch_22d
    move-exception p0

    .line 559
    goto :goto_232

    .line 560
    :catchall_22f
    move-exception v1

    .line 561
    monitor-exit p0

    .line 562
    throw v1
    :try_end_232
    .catch Ljava/lang/Exception; {:try_start_20a .. :try_end_232} :catch_22d

    .line 563
    :goto_232
    iget-object v0, v0, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->b0:Ljava/lang/String;

    .line 565
    const-string v1, "cancelConnectFlowOnBackgroundLeave"

    .line 567
    const-string v2, ""

    .line 569
    invoke-static {v0, v1, p0, v2}, Loz0;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Exception;Ljava/lang/String;)V

    .line 572
    :cond_23b
    :goto_23b
    return-void

    .line 573
    :pswitch_23c  #0x15
    iget-object v0, p0, Lf4;->g:Ljava/lang/Object;

    .line 575
    check-cast v0, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;

    .line 577
    iget-object p0, p0, Lf4;->d:Ljava/lang/Object;

    .line 579
    check-cast p0, Landroid/content/Context;

    .line 581
    const-string v1, "SMD"

    .line 583
    const-string v2, "smdHoldReturnPrompt"

    .line 585
    const-string v3, "onStop"

    .line 587
    iput-object v7, v0, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->Z1:Lf4;

    .line 589
    sget-object v4, Lmz1;->x:Lmz1;

    .line 591
    iget-object v4, v4, Lmz1;->u:Ldc1;

    .line 593
    iget-object v4, v4, Ldc1;->y:Lrb1;

    .line 595
    sget-object v5, Lrb1;->STARTED:Lrb1;

    .line 597
    invoke-virtual {v4, v5}, Lrb1;->isAtLeast(Lrb1;)Z

    .line 600
    move-result v4

    .line 601
    if-eqz v4, :cond_260

    .line 603
    const-string p0, "skip delayed | process still started (in-app navigation)"

    .line 605
    invoke-virtual {v0, v3, v2, v1, p0}, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->u1(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 608
    goto :goto_27b

    .line 609
    :cond_260
    invoke-virtual {v0}, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->A2()Ljava/lang/String;

    .line 612
    move-result-object v4

    .line 613
    if-eqz v4, :cond_270

    .line 615
    const-string p0, "skip delayed | "

    .line 617
    invoke-virtual {p0, v4}, Ljava/lang/String;->concat(Ljava/lang/String;)Ljava/lang/String;

    .line 620
    move-result-object p0

    .line 621
    invoke-virtual {v0, v3, v2, v1, p0}, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->u1(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 624
    goto :goto_27b

    .line 625
    :cond_270
    const-string v4, "app backgrounded with unused SMD hold → toast + notification"

    .line 627
    invoke-virtual {v0, v3, v2, v1, v4}, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->u1(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 630
    invoke-virtual {p0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 633
    invoke-static {p0}, Lb51;->B(Landroid/content/Context;)V

    .line 636
    :goto_27b
    return-void

    .line 637
    :pswitch_27c  #0x14
    iget-object v0, p0, Lf4;->d:Ljava/lang/Object;

    .line 639
    check-cast v0, Lbf1;

    .line 641
    iget-object p0, p0, Lf4;->g:Ljava/lang/Object;

    .line 643
    check-cast p0, Ljava/util/List;

    .line 645
    iput-boolean v8, v0, Lbf1;->z:Z

    .line 647
    iget-object v1, v0, Lbf1;->y:Ljava/util/LinkedHashSet;

    .line 649
    invoke-virtual {v1}, Ljava/util/AbstractCollection;->isEmpty()Z

    .line 652
    move-result v2

    .line 653
    if-eqz v2, :cond_28f

    .line 655
    goto :goto_29f

    .line 656
    :cond_28f
    invoke-static {v1}, Liv;->S0(Ljava/lang/Iterable;)Ljava/util/Set;

    .line 659
    move-result-object v2

    .line 660
    invoke-virtual {v1}, Ljava/util/AbstractCollection;->clear()V

    .line 663
    new-instance v1, Lr5;

    .line 665
    const/4 v3, 0x4

    .line 666
    invoke-direct {v1, v0, p0, v2, v3}, Lr5;-><init>(Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/Object;I)V

    .line 669
    invoke-virtual {v0, v1}, Lbf1;->S(Luu0;)V

    .line 672
    :goto_29f
    return-void

    .line 673
    :pswitch_2a0  #0x13
    iget-object v0, p0, Lf4;->d:Ljava/lang/Object;

    .line 675
    check-cast v0, Lcom/google/android/datatransport/runtime/scheduling/jobscheduling/JobInfoSchedulerService;

    .line 677
    iget-object p0, p0, Lf4;->g:Ljava/lang/Object;

    .line 679
    check-cast p0, Landroid/app/job/JobParameters;

    .line 681
    sget v1, Lcom/google/android/datatransport/runtime/scheduling/jobscheduling/JobInfoSchedulerService;->a:I

    .line 683
    invoke-virtual {v0, p0, v8}, Landroid/app/job/JobService;->jobFinished(Landroid/app/job/JobParameters;Z)V

    .line 686
    return-void

    .line 687
    :pswitch_2ae  #0x12
    iget-object v0, p0, Lf4;->d:Ljava/lang/Object;

    .line 689
    check-cast v0, Lcom/google/firebase/messaging/ImageDownload;

    .line 691
    iget-object p0, p0, Lf4;->g:Ljava/lang/Object;

    .line 693
    check-cast p0, Lcom/google/android/gms/tasks/TaskCompletionSource;

    .line 695
    invoke-static {v0, p0}, Lcom/google/firebase/messaging/ImageDownload;->a(Lcom/google/firebase/messaging/ImageDownload;Lcom/google/android/gms/tasks/TaskCompletionSource;)V

    .line 698
    return-void

    .line 699
    :pswitch_2ba  #0x11
    iget-object v0, p0, Lf4;->d:Ljava/lang/Object;

    .line 701
    check-cast v0, Lg01;

    .line 703
    iget-object p0, p0, Lf4;->g:Ljava/lang/Object;

    .line 705
    check-cast p0, Ldh1;

    .line 707
    invoke-virtual {v0}, Lg01;->l()V

    .line 710
    iget-boolean v1, v0, Lg01;->d:Z

    .line 712
    if-eqz v1, :cond_2d0

    .line 714
    invoke-virtual {v0}, Lg01;->k()Landroid/view/View;

    .line 717
    move-result-object v1

    .line 718
    invoke-virtual {v0, v1}, Lg01;->q(Landroid/view/View;)V

    .line 721
    :cond_2d0
    iput-boolean v8, v0, Lg01;->c:Z

    .line 723
    iput-object v7, v0, Lg01;->e:Lma0;

    .line 725
    invoke-virtual {p0}, Ldh1;->invoke()Ljava/lang/Object;

    .line 728
    return-void

    .line 729
    :pswitch_2d8  #0x10
    iget-object v0, p0, Lf4;->d:Ljava/lang/Object;

    .line 731
    check-cast v0, Lgw0;

    .line 733
    iget-object p0, p0, Lf4;->g:Ljava/lang/Object;

    .line 735
    check-cast p0, Lc52;

    .line 737
    iget-object p0, p0, Lc52;->a:Ljava/lang/Object;

    .line 739
    new-instance v1, Ljava/lang/StringBuilder;

    .line 741
    const-string v2, "UMP "

    .line 743
    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    .line 746
    invoke-virtual {v1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    .line 749
    const-string p0, " timed out within the shared 8000ms budget"

    .line 751
    invoke-virtual {v1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 754
    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    .line 757
    move-result-object p0

    .line 758
    invoke-virtual {v0, p0}, Lgw0;->invoke(Ljava/lang/Object;)Ljava/lang/Object;

    .line 761
    return-void

    .line 762
    :pswitch_2f9  #0xf
    iget-object v0, p0, Lf4;->d:Ljava/lang/Object;

    .line 764
    check-cast v0, Ljava/util/concurrent/Callable;

    .line 766
    iget-object p0, p0, Lf4;->g:Ljava/lang/Object;

    .line 768
    check-cast p0, Lkp1;

    .line 770
    iget-object p0, p0, Lkp1;->d:Ljava/lang/Object;

    .line 772
    check-cast p0, Lyb0;

    .line 774
    :try_start_305
    invoke-interface {v0}, Ljava/util/concurrent/Callable;->call()Ljava/lang/Object;

    .line 777
    move-result-object v0

    .line 778
    invoke-virtual {p0, v0}, Lh1;->i(Ljava/lang/Object;)Z
    :try_end_30c
    .catch Ljava/lang/Exception; {:try_start_305 .. :try_end_30c} :catch_30d

    .line 781
    goto :goto_311

    .line 782
    :catch_30d
    move-exception v0

    .line 783
    invoke-virtual {p0, v0}, Lh1;->j(Ljava/lang/Throwable;)Z

    .line 786
    :goto_311
    return-void

    .line 787
    :pswitch_312  #0xe
    iget-object v0, p0, Lf4;->d:Ljava/lang/Object;

    .line 789
    check-cast v0, Lx60;

    .line 791
    iget-object p0, p0, Lf4;->g:Ljava/lang/Object;

    .line 793
    check-cast p0, Ljava/lang/Runnable;

    .line 795
    iget v1, v0, Lx60;->g:I

    .line 797
    invoke-static {v1}, Landroid/os/Process;->setThreadPriority(I)V

    .line 800
    iget-object v0, v0, Lx60;->r:Landroid/os/StrictMode$ThreadPolicy;

    .line 802
    if-eqz v0, :cond_326

    .line 804
    invoke-static {v0}, Landroid/os/StrictMode;->setThreadPolicy(Landroid/os/StrictMode$ThreadPolicy;)V

    .line 807
    :cond_326
    invoke-interface {p0}, Ljava/lang/Runnable;->run()V

    .line 810
    return-void

    .line 811
    :pswitch_32a  #0xd
    iget-object v0, p0, Lf4;->d:Ljava/lang/Object;

    .line 813
    check-cast v0, Li40;

    .line 815
    iget-object p0, p0, Lf4;->g:Ljava/lang/Object;

    .line 817
    check-cast p0, Ljava/lang/String;

    .line 819
    sget-object v1, Ljava/lang/Boolean;->FALSE:Ljava/lang/Boolean;

    .line 821
    invoke-virtual {v0, p0, v1}, Li40;->d(Ljava/lang/String;Ljava/lang/Boolean;)V

    .line 824
    return-void

    .line 825
    :pswitch_338  #0xc
    iget-object v0, p0, Lf4;->d:Ljava/lang/Object;

    .line 827
    check-cast v0, Ljava/util/List;

    .line 829
    iget-object p0, p0, Lf4;->g:Ljava/lang/Object;

    .line 831
    check-cast p0, Ly00;

    .line 833
    invoke-interface {v0}, Ljava/lang/Iterable;->iterator()Ljava/util/Iterator;

    .line 836
    move-result-object v0

    .line 837
    :goto_344
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    .line 840
    move-result v1

    .line 841
    if-eqz v1, :cond_36f

    .line 843
    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    .line 846
    move-result-object v1

    .line 847
    check-cast v1, Lql;

    .line 849
    iget-object v2, p0, Ly00;->e:Ljava/lang/Object;

    .line 851
    iget-object v3, v1, Lql;->a:Lrl;

    .line 853
    invoke-virtual {v3, v2}, Lrl;->e(Ljava/lang/Object;)Z

    .line 856
    move-result v2

    .line 857
    if-eqz v2, :cond_364

    .line 859
    new-instance v2, Ls10;

    .line 861
    invoke-virtual {v3}, Lrl;->d()I

    .line 864
    move-result v3

    .line 865
    invoke-direct {v2, v3}, Ls10;-><init>(I)V

    .line 868
    goto :goto_366

    .line 869
    :cond_364
    sget-object v2, Lr10;->a:Lr10;

    .line 871
    :goto_366
    iget-object v1, v1, Lql;->b:Lrz1;

    .line 873
    invoke-virtual {v1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 876
    invoke-virtual {v1, v2}, Lrz1;->g(Ljava/lang/Object;)Ljava/lang/Object;

    .line 879
    goto :goto_344

    .line 880
    :cond_36f
    return-void

    .line 881
    :pswitch_370  #0xb
    iget-object v0, p0, Lf4;->d:Ljava/lang/Object;

    .line 883
    check-cast v0, Lgb1;

    .line 885
    iget-object p0, p0, Lf4;->g:Ljava/lang/Object;

    .line 887
    check-cast p0, Lz02;

    .line 889
    monitor-enter v0

    .line 890
    :try_start_379
    iget-object v1, v0, Lgb1;->b:Ljava/util/Set;

    .line 892
    if-nez v1, :cond_385

    .line 894
    iget-object v1, v0, Lgb1;->a:Ljava/util/Set;

    .line 896
    invoke-interface {v1, p0}, Ljava/util/Set;->add(Ljava/lang/Object;)Z

    .line 899
    goto :goto_38e

    .line 900
    :catchall_383
    move-exception p0

    .line 901
    goto :goto_390

    .line 902
    :cond_385
    iget-object v1, v0, Lgb1;->b:Ljava/util/Set;

    .line 904
    invoke-interface {p0}, Lz02;->get()Ljava/lang/Object;

    .line 907
    move-result-object p0

    .line 908
    invoke-interface {v1, p0}, Ljava/util/Set;->add(Ljava/lang/Object;)Z
    :try_end_38e
    .catchall {:try_start_379 .. :try_end_38e} :catchall_383

    .line 911
    :goto_38e
    monitor-exit v0

    .line 912
    return-void

    .line 913
    :goto_390
    :try_start_390
    monitor-exit v0
    :try_end_391
    .catchall {:try_start_390 .. :try_end_391} :catchall_383

    .line 914
    throw p0

    .line 915
    :pswitch_392  #0xa
    iget-object v0, p0, Lf4;->d:Ljava/lang/Object;

    .line 917
    check-cast v0, Lku1;

    .line 919
    iget-object p0, p0, Lf4;->g:Ljava/lang/Object;

    .line 921
    check-cast p0, Lz02;

    .line 923
    iget-object v1, v0, Lku1;->b:Lz02;

    .line 925
    sget-object v2, Lku1;->d:Llx;

    .line 927
    if-ne v1, v2, :cond_3af

    .line 929
    monitor-enter v0

    .line 930
    :try_start_3a1
    iget-object v1, v0, Lku1;->a:Lib0;

    .line 932
    iput-object v7, v0, Lku1;->a:Lib0;

    .line 934
    iput-object p0, v0, Lku1;->b:Lz02;

    .line 936
    monitor-exit v0
    :try_end_3a8
    .catchall {:try_start_3a1 .. :try_end_3a8} :catchall_3ac

    .line 937
    invoke-interface {v1, p0}, Lib0;->c(Lz02;)V

    .line 940
    goto :goto_3b4

    .line 941
    :catchall_3ac
    move-exception p0

    .line 942
    :try_start_3ad
    monitor-exit v0
    :try_end_3ae
    .catchall {:try_start_3ad .. :try_end_3ae} :catchall_3ac

    .line 943
    throw p0

    .line 944
    :cond_3af
    const-string p0, "provide() can be called only once."

    .line 946
    invoke-static {p0}, Lzo;->g(Ljava/lang/String;)V

    .line 949
    :goto_3b4
    return-void

    .line 950
    :pswitch_3b5  #0x9
    iget-object v0, p0, Lf4;->d:Ljava/lang/Object;

    .line 952
    check-cast v0, Lr8;

    .line 954
    iget-object p0, p0, Lf4;->g:Ljava/lang/Object;

    .line 956
    check-cast p0, Los1;

    .line 958
    iget-object v1, v0, Lcx;->a:Ldc1;

    .line 960
    new-instance v2, Luw;

    .line 962
    invoke-direct {v2, p0, v0}, Luw;-><init>(Los1;Ldx;)V

    .line 965
    invoke-virtual {v1, v2}, Ldc1;->f(Lzb1;)V

    .line 968
    return-void

    .line 969
    :pswitch_3c8  #0x8
    iget-object v0, p0, Lf4;->d:Ljava/lang/Object;

    .line 971
    check-cast v0, Lma3;

    .line 973
    iget-object p0, p0, Lf4;->g:Ljava/lang/Object;

    .line 975
    check-cast p0, Ljava/util/UUID;

    .line 977
    invoke-virtual {p0}, Ljava/util/UUID;->toString()Ljava/lang/String;

    .line 980
    move-result-object p0

    .line 981
    invoke-virtual {p0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 984
    invoke-static {v0, p0}, Ljb1;->e(Lma3;Ljava/lang/String;)V

    .line 987
    return-void

    .line 988
    :pswitch_3db  #0x7
    iget-object v0, p0, Lf4;->d:Ljava/lang/Object;

    .line 990
    check-cast v0, Landroidx/work/impl/WorkDatabase;

    .line 992
    iget-object p0, p0, Lf4;->g:Ljava/lang/Object;

    .line 994
    check-cast p0, Lma3;

    .line 996
    invoke-virtual {v0}, Landroidx/work/impl/WorkDatabase;->workSpecDao()Landroidx/work/impl/model/WorkSpecDao;

    .line 999
    move-result-object v0

    .line 1000
    invoke-interface {v0}, Landroidx/work/impl/model/WorkSpecDao;->d()Ljava/util/List;

    .line 1003
    move-result-object v0

    .line 1004
    invoke-interface {v0}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    .line 1007
    move-result-object v0

    .line 1008
    :goto_3ef
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    .line 1011
    move-result v1

    .line 1012
    if-eqz v1, :cond_3ff

    .line 1014
    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    .line 1017
    move-result-object v1

    .line 1018
    check-cast v1, Ljava/lang/String;

    .line 1020
    invoke-static {p0, v1}, Ljb1;->e(Lma3;Ljava/lang/String;)V

    .line 1023
    goto :goto_3ef

    .line 1024
    :cond_3ff
    return-void

    .line 1025
    :pswitch_400  #0x6
    iget-object v0, p0, Lf4;->d:Ljava/lang/Object;

    .line 1027
    check-cast v0, Lcom/journeyapps/barcodescanner/camera/CameraInstance;

    .line 1029
    iget-object p0, p0, Lf4;->g:Ljava/lang/Object;

    .line 1031
    check-cast p0, Lcom/journeyapps/barcodescanner/camera/CameraParametersCallback;

    .line 1033
    invoke-static {v0, p0}, Lcom/journeyapps/barcodescanner/camera/CameraInstance;->d(Lcom/journeyapps/barcodescanner/camera/CameraInstance;Lcom/journeyapps/barcodescanner/camera/CameraParametersCallback;)V

    .line 1036
    return-void

    .line 1037
    :pswitch_40c  #0x5
    iget-object v0, p0, Lf4;->d:Ljava/lang/Object;

    .line 1039
    check-cast v0, Llh2;

    .line 1041
    iget-object p0, p0, Lf4;->g:Ljava/lang/Object;

    .line 1043
    check-cast p0, Ljava/lang/Runnable;

    .line 1045
    :try_start_414
    invoke-interface {p0}, Ljava/lang/Runnable;->run()V
    :try_end_417
    .catchall {:try_start_414 .. :try_end_417} :catchall_41b

    .line 1048
    invoke-virtual {v0}, Llh2;->a()V

    .line 1051
    return-void

    .line 1052
    :catchall_41b
    move-exception p0

    .line 1053
    invoke-virtual {v0}, Llh2;->a()V

    .line 1056
    throw p0

    .line 1057
    :pswitch_420  #0x4
    iget-object v0, p0, Lf4;->d:Ljava/lang/Object;

    .line 1059
    check-cast v0, Lbw;

    .line 1061
    iget-object p0, p0, Lf4;->g:Ljava/lang/Object;

    .line 1063
    check-cast p0, Lv31;

    .line 1065
    invoke-virtual {v0, p0}, Lbw;->p(Lv31;)V

    .line 1068
    return-void

    .line 1069
    :pswitch_42c  #0x3
    iget-object v0, p0, Lf4;->d:Ljava/lang/Object;

    .line 1071
    check-cast v0, Lbw;

    .line 1073
    iget-object p0, p0, Lf4;->g:Ljava/lang/Object;

    .line 1075
    check-cast p0, Lcom/google/common/util/concurrent/ListenableFuture;

    .line 1077
    :try_start_434
    invoke-interface {p0}, Ljava/util/concurrent/Future;->isCancelled()Z

    .line 1080
    move-result v1

    .line 1081
    if-eqz v1, :cond_442

    .line 1083
    iput-object v7, v0, Lbw;->A:Lv31;

    .line 1085
    invoke-virtual {v0, v8}, Lq0;->cancel(Z)Z
    :try_end_43f
    .catchall {:try_start_434 .. :try_end_43f} :catchall_440

    .line 1088
    goto :goto_453

    .line 1089
    :catchall_440
    move-exception p0

    .line 1090
    goto :goto_457

    .line 1091
    :cond_442
    :try_start_442
    invoke-static {p0}, Lbw0;->b(Ljava/util/concurrent/Future;)Ljava/lang/Object;
    :try_end_445
    .catch Ljava/util/concurrent/ExecutionException; {:try_start_442 .. :try_end_445} :catch_44b
    .catchall {:try_start_442 .. :try_end_445} :catchall_446

    .line 1094
    goto :goto_453

    .line 1095
    :catchall_446
    move-exception p0

    .line 1096
    :try_start_447
    invoke-virtual {v0, p0}, Lbw;->q(Ljava/lang/Throwable;)V

    .line 1099
    goto :goto_453

    .line 1100
    :catch_44b
    move-exception p0

    .line 1101
    invoke-virtual {p0}, Ljava/lang/Throwable;->getCause()Ljava/lang/Throwable;

    .line 1104
    move-result-object p0

    .line 1105
    invoke-virtual {v0, p0}, Lbw;->q(Ljava/lang/Throwable;)V
    :try_end_453
    .catchall {:try_start_447 .. :try_end_453} :catchall_440

    .line 1108
    :goto_453
    invoke-virtual {v0, v7}, Lbw;->p(Lv31;)V

    .line 1111
    return-void

    .line 1112
    :goto_457
    invoke-virtual {v0, v7}, Lbw;->p(Lv31;)V

    .line 1115
    throw p0

    .line 1116
    :pswitch_45b  #0x2
    iget-object v0, p0, Lf4;->d:Ljava/lang/Object;

    .line 1118
    check-cast v0, Lcom/jimbovpn/jimbo2023/app/aether/AetherVpnService;

    .line 1120
    iget-object p0, p0, Lf4;->g:Ljava/lang/Object;

    .line 1122
    check-cast p0, Ljava/lang/Process;

    .line 1124
    sget v3, Lcom/jimbovpn/jimbo2023/app/aether/AetherVpnService;->C:I

    .line 1126
    :try_start_465
    invoke-virtual {p0}, Ljava/lang/Process;->getInputStream()Ljava/io/InputStream;

    .line 1129
    move-result-object v3

    .line 1130
    invoke-virtual {v3}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 1133
    sget-object v4, Lst;->a:Ljava/nio/charset/Charset;

    .line 1135
    new-instance v5, Ljava/io/InputStreamReader;

    .line 1137
    invoke-direct {v5, v3, v4}, Ljava/io/InputStreamReader;-><init>(Ljava/io/InputStream;Ljava/nio/charset/Charset;)V

    .line 1140
    new-instance v3, Ljava/io/BufferedReader;

    .line 1142
    invoke-direct {v3, v5, v2}, Ljava/io/BufferedReader;-><init>(Ljava/io/Reader;I)V
    :try_end_478
    .catchall {:try_start_465 .. :try_end_478} :catchall_4af

    .line 1145
    :try_start_478
    new-instance v2, Lxe;

    .line 1147
    invoke-direct {v2, v3, v1}, Lxe;-><init>(Ljava/lang/Object;I)V

    .line 1150
    new-instance v1, Le00;

    .line 1152
    invoke-direct {v1, v2}, Le00;-><init>(Lzg2;)V

    .line 1155
    invoke-virtual {v1}, Le00;->iterator()Ljava/util/Iterator;

    .line 1158
    move-result-object v1

    .line 1159
    :goto_486
    invoke-interface {v1}, Ljava/util/Iterator;->hasNext()Z

    .line 1162
    move-result v2

    .line 1163
    if-eqz v2, :cond_49a

    .line 1165
    invoke-interface {v1}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    .line 1168
    move-result-object v2

    .line 1169
    check-cast v2, Ljava/lang/String;

    .line 1171
    sget v4, Lcom/jimbovpn/jimbo2023/app/aether/AetherVpnService;->C:I

    .line 1173
    invoke-virtual {v2}, Ljava/lang/Object;->getClass()Ljava/lang/Class;
    :try_end_497
    .catchall {:try_start_478 .. :try_end_497} :catchall_498

    .line 1176
    goto :goto_486

    .line 1177
    :catchall_498
    move-exception v1

    .line 1178
    goto :goto_4a3

    .line 1179
    :cond_49a
    :try_start_49a
    invoke-interface {v3}, Ljava/io/Closeable;->close()V
    :try_end_49d
    .catchall {:try_start_49a .. :try_end_49d} :catchall_4a1

    .line 1182
    :try_start_49d
    invoke-interface {v3}, Ljava/io/Closeable;->close()V
    :try_end_4a0
    .catchall {:try_start_49d .. :try_end_4a0} :catchall_4af

    .line 1185
    goto :goto_4af

    .line 1186
    :catchall_4a1
    move-exception v1

    .line 1187
    goto :goto_4a9

    .line 1188
    :goto_4a3
    :try_start_4a3
    throw v1
    :try_end_4a4
    .catchall {:try_start_4a3 .. :try_end_4a4} :catchall_4a4

    .line 1189
    :catchall_4a4
    move-exception v2

    .line 1190
    :try_start_4a5
    invoke-static {v3, v1}, Lxb3;->d(Ljava/io/Closeable;Ljava/lang/Throwable;)V

    .line 1193
    throw v2
    :try_end_4a9
    .catchall {:try_start_4a5 .. :try_end_4a9} :catchall_4a1

    .line 1194
    :goto_4a9
    :try_start_4a9
    throw v1
    :try_end_4aa
    .catchall {:try_start_4a9 .. :try_end_4aa} :catchall_4aa

    .line 1195
    :catchall_4aa
    move-exception v2

    .line 1196
    :try_start_4ab
    invoke-static {v3, v1}, Lxb3;->d(Ljava/io/Closeable;Ljava/lang/Throwable;)V

    .line 1199
    throw v2
    :try_end_4af
    .catchall {:try_start_4ab .. :try_end_4af} :catchall_4af

    .line 1200
    :catchall_4af
    :goto_4af
    :try_start_4af
    invoke-virtual {p0}, Ljava/lang/Process;->waitFor()I
    :try_end_4b2
    .catchall {:try_start_4af .. :try_end_4b2} :catchall_4b2

    .line 1203
    :catchall_4b2
    iget-boolean p0, v0, Lcom/jimbovpn/jimbo2023/app/aether/AetherVpnService;->v:Z

    .line 1205
    if-eqz p0, :cond_4c3

    .line 1207
    iget-object p0, v0, Lcom/jimbovpn/jimbo2023/app/aether/AetherVpnService;->g:Ljava/util/concurrent/atomic/AtomicBoolean;

    .line 1209
    invoke-virtual {p0}, Ljava/util/concurrent/atomic/AtomicBoolean;->get()Z

    .line 1212
    move-result p0

    .line 1213
    if-nez p0, :cond_4c3

    .line 1215
    const-string p0, "Aether TUN adapter stopped"

    .line 1217
    invoke-virtual {v0, p0}, Lcom/jimbovpn/jimbo2023/app/aether/AetherVpnService;->c(Ljava/lang/String;)V

    .line 1220
    :cond_4c3
    return-void

    .line 1221
    :pswitch_4c4  #0x1
    iget-object v0, p0, Lf4;->d:Ljava/lang/Object;

    .line 1223
    check-cast v0, Ljava/lang/Process;

    .line 1225
    iget-object p0, p0, Lf4;->g:Ljava/lang/Object;

    .line 1227
    move-object v4, p0

    .line 1228
    check-cast v4, Lwu0;

    .line 1230
    new-instance p0, Ljava/util/LinkedHashMap;

    .line 1232
    invoke-direct {p0}, Ljava/util/LinkedHashMap;-><init>()V

    .line 1235
    :try_start_4d2
    invoke-virtual {v0}, Ljava/lang/Process;->getInputStream()Ljava/io/InputStream;

    .line 1238
    move-result-object p0

    .line 1239
    invoke-virtual {p0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 1242
    sget-object v5, Lst;->a:Ljava/nio/charset/Charset;

    .line 1244
    new-instance v6, Ljava/io/InputStreamReader;

    .line 1246
    invoke-direct {v6, p0, v5}, Ljava/io/InputStreamReader;-><init>(Ljava/io/InputStream;Ljava/nio/charset/Charset;)V

    .line 1249
    new-instance p0, Ljava/io/BufferedReader;

    .line 1251
    invoke-direct {p0, v6, v2}, Ljava/io/BufferedReader;-><init>(Ljava/io/Reader;I)V
    :try_end_4e5
    .catch Ljava/lang/Exception; {:try_start_4d2 .. :try_end_4e5} :catch_54d

    .line 1254
    :try_start_4e5
    new-instance v2, Lxe;

    .line 1256
    invoke-direct {v2, p0, v1}, Lxe;-><init>(Ljava/lang/Object;I)V

    .line 1259
    new-instance v1, Le00;

    .line 1261
    invoke-direct {v1, v2}, Le00;-><init>(Lzg2;)V

    .line 1264
    invoke-virtual {v1}, Le00;->iterator()Ljava/util/Iterator;

    .line 1267
    move-result-object v1

    .line 1268
    :cond_4f3
    :goto_4f3
    invoke-interface {v1}, Ljava/util/Iterator;->hasNext()Z

    .line 1271
    move-result v2

    .line 1272
    if-eqz v2, :cond_543

    .line 1274
    invoke-interface {v1}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    .line 1277
    move-result-object v2

    .line 1278
    check-cast v2, Ljava/lang/String;

    .line 1280
    const-string v5, "Operation not permitted"

    .line 1282
    invoke-static {v2, v5, v8}, Lsr2;->X(Ljava/lang/CharSequence;Ljava/lang/CharSequence;Z)Z

    .line 1285
    move-result v5

    .line 1286
    if-eqz v5, :cond_50c

    .line 1288
    const-string v2, "transport blocked by OS/network policy"

    .line 1290
    goto :goto_53e

    .line 1291
    :catchall_50a
    move-exception v1

    .line 1292
    goto :goto_547

    .line 1293
    :cond_50c
    const-string v5, "startup timed out"

    .line 1295
    invoke-static {v2, v5, v8}, Lsr2;->X(Ljava/lang/CharSequence;Ljava/lang/CharSequence;Z)Z

    .line 1298
    move-result v5

    .line 1299
    if-eqz v5, :cond_517

    .line 1301
    const-string v2, "transport startup timed out"

    .line 1303
    goto :goto_53e

    .line 1304
    :cond_517
    const-string v5, "tunnel ended"

    .line 1306
    invoke-static {v2, v5, v8}, Lsr2;->X(Ljava/lang/CharSequence;Ljava/lang/CharSequence;Z)Z

    .line 1309
    move-result v5

    .line 1310
    if-eqz v5, :cond_522

    .line 1312
    const-string v2, "transport tunnel ended"

    .line 1314
    goto :goto_53e

    .line 1315
    :cond_522
    const-string v5, "SOCKS"

    .line 1317
    invoke-static {v2, v5, v8}, Lsr2;->X(Ljava/lang/CharSequence;Ljava/lang/CharSequence;Z)Z

    .line 1320
    move-result v5

    .line 1321
    if-eqz v5, :cond_53d

    .line 1323
    const-string v5, "listen"

    .line 1325
    invoke-static {v2, v5, v8}, Lsr2;->X(Ljava/lang/CharSequence;Ljava/lang/CharSequence;Z)Z

    .line 1328
    move-result v5

    .line 1329
    if-nez v5, :cond_53a

    .line 1331
    const-string v5, "ready"

    .line 1333
    invoke-static {v2, v5, v8}, Lsr2;->X(Ljava/lang/CharSequence;Ljava/lang/CharSequence;Z)Z

    .line 1336
    move-result v2

    .line 1337
    if-eqz v2, :cond_53d

    .line 1339
    :cond_53a
    const-string v2, "local SOCKS ready"

    .line 1341
    goto :goto_53e

    .line 1342
    :cond_53d
    move-object v2, v7

    .line 1343
    :goto_53e
    if-eqz v2, :cond_4f3

    .line 1345
    sget-object v2, Llw0;->ADMOB:Llw0;
    :try_end_542
    .catchall {:try_start_4e5 .. :try_end_542} :catchall_50a

    .line 1347
    goto :goto_4f3

    .line 1348
    :cond_543
    :try_start_543
    invoke-interface {p0}, Ljava/io/Closeable;->close()V
    :try_end_546
    .catch Ljava/lang/Exception; {:try_start_543 .. :try_end_546} :catch_54d

    .line 1351
    goto :goto_54d

    .line 1352
    :goto_547
    :try_start_547
    throw v1
    :try_end_548
    .catchall {:try_start_547 .. :try_end_548} :catchall_548

    .line 1353
    :catchall_548
    move-exception v2

    .line 1354
    :try_start_549
    invoke-static {p0, v1}, Lxb3;->d(Ljava/io/Closeable;Ljava/lang/Throwable;)V

    .line 1357
    throw v2
    :try_end_54d
    .catch Ljava/lang/Exception; {:try_start_549 .. :try_end_54d} :catch_54d

    .line 1358
    :catch_54d
    :goto_54d
    :try_start_54d
    invoke-virtual {v0}, Ljava/lang/Process;->waitFor()I

    .line 1361
    move-result p0

    .line 1362
    invoke-static {p0}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    .line 1365
    move-result-object p0
    :try_end_555
    .catchall {:try_start_54d .. :try_end_555} :catchall_556

    .line 1366
    goto :goto_55d

    .line 1367
    :catchall_556
    move-exception p0

    .line 1368
    new-instance v1, Lj82;

    .line 1370
    invoke-direct {v1, p0}, Lj82;-><init>(Ljava/lang/Throwable;)V

    .line 1373
    move-object p0, v1

    .line 1374
    :goto_55d
    invoke-static {v3}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    .line 1377
    move-result-object v1

    .line 1378
    instance-of v2, p0, Lj82;

    .line 1380
    if-eqz v2, :cond_566

    .line 1382
    move-object p0, v1

    .line 1383
    :cond_566
    check-cast p0, Ljava/lang/Number;

    .line 1385
    invoke-virtual {p0}, Ljava/lang/Number;->intValue()I

    .line 1388
    move-result v1

    .line 1389
    sget-object v2, Le5;->b:Ljava/util/concurrent/atomic/AtomicReference;

    .line 1391
    :cond_56e
    invoke-virtual {v2, v0, v7}, Ljava/util/concurrent/atomic/AtomicReference;->compareAndSet(Ljava/lang/Object;Ljava/lang/Object;)Z

    .line 1394
    move-result p0

    .line 1395
    if-eqz p0, :cond_57c

    .line 1397
    invoke-static {v1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    .line 1400
    move-result-object p0

    .line 1401
    invoke-interface {v4, p0}, Lwu0;->invoke(Ljava/lang/Object;)Ljava/lang/Object;

    .line 1404
    goto :goto_582

    .line 1405
    :cond_57c
    invoke-virtual {v2}, Ljava/util/concurrent/atomic/AtomicReference;->get()Ljava/lang/Object;

    .line 1408
    move-result-object p0

    .line 1409
    if-eq p0, v0, :cond_56e

    .line 1411
    :goto_582
    return-void

    .line 1412
    :pswitch_583  #0x0
    iget-object v0, p0, Lf4;->d:Ljava/lang/Object;

    .line 1414
    check-cast v0, Landroid/content/Context;

    .line 1416
    iget-object p0, p0, Lf4;->g:Ljava/lang/Object;

    .line 1418
    check-cast p0, Landroid/os/Handler;

    .line 1420
    sget-object v1, Li4;->a:Ljava/util/concurrent/atomic/AtomicBoolean;

    .line 1422
    new-instance v1, Lg4;

    .line 1424
    invoke-direct {v1, p0}, Lg4;-><init>(Landroid/os/Handler;)V

    .line 1427
    invoke-static {v0, v1}, Lcom/google/android/gms/ads/MobileAds;->initialize(Landroid/content/Context;Lcom/google/android/gms/ads/initialization/OnInitializationCompleteListener;)V

    .line 1430
    return-void

    .line 1431
    :pswitch_data_596
    .packed-switch 0x0
        :pswitch_583  #00000000
        :pswitch_4c4  #00000001
        :pswitch_45b  #00000002
        :pswitch_42c  #00000003
        :pswitch_420  #00000004
        :pswitch_40c  #00000005
        :pswitch_400  #00000006
        :pswitch_3db  #00000007
        :pswitch_3c8  #00000008
        :pswitch_3b5  #00000009
        :pswitch_392  #0000000a
        :pswitch_370  #0000000b
        :pswitch_338  #0000000c
        :pswitch_32a  #0000000d
        :pswitch_312  #0000000e
        :pswitch_2f9  #0000000f
        :pswitch_2d8  #00000010
        :pswitch_2ba  #00000011
        :pswitch_2ae  #00000012
        :pswitch_2a0  #00000013
        :pswitch_27c  #00000014
        :pswitch_23c  #00000015
        :pswitch_1a6  #00000016
        :pswitch_f6  #00000017
        :pswitch_7d  #00000018
        :pswitch_71  #00000019
        :pswitch_4b  #0000001a
        :pswitch_2a  #0000001b
        :pswitch_1e  #0000001c
    .end packed-switch
.end method
