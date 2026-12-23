# classes3.dex

.class public final Lxn2;
.super Ljava/lang/Object;
.source "SourceFile"


# instance fields
.field public final a:Lwd;

.field public b:Lcom/google/android/gms/ads/interstitial/InterstitialAd;

.field public c:Z

.field public d:Lgg2;

.field public e:Landroid/app/Activity;

.field public f:Z


# direct methods
.method public constructor <init>(Lwd;)V
    .registers 2

    .line 1
    invoke-virtual {p1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 4
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 7
    iput-object p1, p0, Lxn2;->a:Lwd;

    .line 9
    return-void
.end method

.method public static b(Landroid/app/Activity;Lgg2;)Z
    .registers 3

    .line 1
    invoke-virtual {p1}, Lgg2;->a()Z

    .line 4
    move-result p1

    .line 5
    if-eqz p1, :cond_37

    .line 7
    invoke-virtual {p0}, Landroid/app/Activity;->isFinishing()Z

    .line 10
    move-result p1

    .line 11
    if-nez p1, :cond_37

    .line 13
    invoke-virtual {p0}, Landroid/app/Activity;->isDestroyed()Z

    .line 16
    move-result p1

    .line 17
    if-eqz p1, :cond_13

    .line 19
    goto :goto_37

    .line 20
    :cond_13
    instance-of p1, p0, Lac1;

    .line 22
    if-eqz p1, :cond_1b

    .line 24
    move-object p1, p0

    .line 25
    check-cast p1, Lac1;

    .line 27
    goto :goto_1c

    .line 28
    :cond_1b
    const/4 p1, 0x0

    .line 29
    :goto_1c
    if-nez p1, :cond_1f

    .line 31
    goto :goto_37

    .line 32
    :cond_1f
    invoke-interface {p1}, Lac1;->g()Lpl;

    .line 35
    move-result-object p1

    .line 36
    invoke-virtual {p1}, Lpl;->j()Lrb1;

    .line 39
    move-result-object p1

    .line 40
    sget-object v0, Lrb1;->RESUMED:Lrb1;

    .line 42
    invoke-virtual {p1, v0}, Lrb1;->isAtLeast(Lrb1;)Z

    .line 45
    move-result p1

    .line 46
    if-eqz p1, :cond_37

    .line 48
    invoke-virtual {p0}, Landroid/app/Activity;->hasWindowFocus()Z

    .line 51
    move-result p0

    .line 52
    if-eqz p0, :cond_37

    .line 54
    const/4 p0, 0x1

    .line 55
    return p0

    .line 56
    :cond_37
    :goto_37
    const/4 p0, 0x0

    .line 57
    return p0
.end method


# virtual methods
.method public final a()V
    .registers 2

    .line 1
    iget-object v0, p0, Lxn2;->b:Lcom/google/android/gms/ads/interstitial/InterstitialAd;

    .line 3
    if-eqz v0, :cond_6

    .line 5
    sget-object v0, Llw0;->ADMOB:Llw0;

    .line 7
    :cond_6
    const/4 v0, 0x0

    .line 8
    iput-object v0, p0, Lxn2;->b:Lcom/google/android/gms/ads/interstitial/InterstitialAd;

    .line 10
    const/4 v0, 0x0

    .line 11
    iput-boolean v0, p0, Lxn2;->f:Z

    .line 13
    return-void
.end method

.method public final c(Ljava/lang/String;Z)V
    .registers 10

    .line 1
    iget-object v2, p0, Lxn2;->e:Landroid/app/Activity;

    .line 3
    const/4 v0, 0x0

    .line 4
    if-eqz v2, :cond_11

    .line 6
    invoke-virtual {v2}, Landroid/app/Activity;->isFinishing()Z

    .line 9
    move-result v1

    .line 10
    if-nez v1, :cond_11

    .line 12
    invoke-virtual {v2}, Landroid/app/Activity;->isDestroyed()Z

    .line 15
    move-result v1

    .line 16
    if-eqz v1, :cond_13

    .line 18
    :cond_11
    move-object v4, p0

    .line 19
    goto :goto_50

    .line 20
    :cond_13
    sget v1, Lj4;->a:I

    .line 22
    invoke-static {v2}, Ljv;->F(Landroid/content/Context;)Z

    .line 25
    move-result v1

    .line 26
    if-eqz v1, :cond_2e

    .line 28
    iput-boolean v0, p0, Lxn2;->c:Z

    .line 30
    iget-object p1, p0, Lxn2;->d:Lgg2;

    .line 32
    const-string p2, "openvpn_ads_disabled"

    .line 34
    if-eqz p1, :cond_26

    .line 36
    invoke-virtual {p1, p2}, Lgg2;->c(Ljava/lang/String;)V

    .line 39
    :cond_26
    iget-object p0, p0, Lxn2;->d:Lgg2;

    .line 41
    if-eqz p0, :cond_2d

    .line 43
    invoke-virtual {p0, p2}, Lgg2;->b(Ljava/lang/String;)V

    .line 46
    :cond_2d
    return-void

    .line 47
    :cond_2e
    new-instance v0, Lcom/google/android/gms/ads/admanager/AdManagerAdRequest$Builder;

    .line 49
    invoke-direct {v0}, Lcom/google/android/gms/ads/admanager/AdManagerAdRequest$Builder;-><init>()V

    .line 52
    invoke-virtual {v0}, Lcom/google/android/gms/ads/admanager/AdManagerAdRequest$Builder;->build()Lcom/google/android/gms/ads/admanager/AdManagerAdRequest;

    .line 55
    move-result-object v6

    .line 56
    invoke-virtual {v6}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 59
    sget-object v0, Lxp2;->d:Lwp2;

    .line 61
    const/4 v1, 0x0

    .line 62
    if-eqz v0, :cond_44

    .line 64
    iget-boolean v3, v0, Lwp2;->d:Z

    .line 66
    if-eqz v3, :cond_44

    .line 68
    move-object v1, v0

    .line 69
    :cond_44
    new-instance v0, Lwn2;

    .line 71
    move-object v4, p0

    .line 72
    move-object v5, p1

    .line 73
    move v3, p2

    .line 74
    invoke-direct/range {v0 .. v5}, Lwn2;-><init>(Lwp2;Landroid/app/Activity;ZLxn2;Ljava/lang/String;)V

    .line 77
    invoke-static {v2, v5, v6, v0}, Lcom/google/android/gms/ads/interstitial/InterstitialAd;->load(Landroid/content/Context;Ljava/lang/String;Lcom/google/android/gms/ads/AdRequest;Lcom/google/android/gms/ads/interstitial/InterstitialAdLoadCallback;)V

    .line 80
    return-void

    .line 81
    :goto_50
    iput-boolean v0, v4, Lxn2;->c:Z

    .line 83
    sget-object p0, Llw0;->ADMOB:Llw0;

    .line 85
    return-void
.end method

.method public final d()Lav1;
    .registers 4

    .line 1
    iget-object v0, p0, Lxn2;->d:Lgg2;

    .line 3
    const/4 v1, 0x0

    .line 4
    if-nez v0, :cond_6

    .line 6
    return-object v1

    .line 7
    :cond_6
    iget-object p0, p0, Lxn2;->e:Landroid/app/Activity;

    .line 9
    if-nez p0, :cond_b

    .line 11
    return-object v1

    .line 12
    :cond_b
    invoke-virtual {v0}, Lgg2;->a()Z

    .line 15
    move-result v2

    .line 16
    if-nez v2, :cond_12

    .line 18
    return-object v1

    .line 19
    :cond_12
    invoke-virtual {p0}, Landroid/app/Activity;->isFinishing()Z

    .line 22
    move-result v2

    .line 23
    if-nez v2, :cond_24

    .line 25
    invoke-virtual {p0}, Landroid/app/Activity;->isDestroyed()Z

    .line 28
    move-result v2

    .line 29
    if-eqz v2, :cond_1f

    .line 31
    goto :goto_24

    .line 32
    :cond_1f
    new-instance v1, Lav1;

    .line 34
    invoke-direct {v1, p0, v0}, Lav1;-><init>(Ljava/lang/Object;Ljava/lang/Object;)V

    .line 37
    :cond_24
    :goto_24
    return-object v1
.end method

.method public final e(Landroid/app/Activity;Lgg2;)V
    .registers 9

    .line 1
    iget-boolean v0, p0, Lxn2;->f:Z

    .line 3
    if-eqz v0, :cond_7

    .line 5
    sget-object p0, Llw0;->ADMOB:Llw0;

    .line 7
    return-void

    .line 8
    :cond_7
    iget-object v0, p0, Lxn2;->b:Lcom/google/android/gms/ads/interstitial/InterstitialAd;

    .line 10
    if-nez v0, :cond_18

    .line 12
    sget-object p0, Llw0;->ADMOB:Llw0;

    .line 14
    const-string p0, "show_null_ad"

    .line 16
    invoke-virtual {p2, p0}, Lgg2;->c(Ljava/lang/String;)V

    .line 19
    const-string p0, "smc_show_null_ad"

    .line 21
    invoke-virtual {p2, p0}, Lgg2;->b(Ljava/lang/String;)V

    .line 24
    return-void

    .line 25
    :cond_18
    invoke-static {p1, p2}, Lxn2;->b(Landroid/app/Activity;Lgg2;)Z

    .line 28
    move-result v1

    .line 29
    iget-object v2, p2, Lgg2;->a:Lcom/jimbovpn/jimbo2023/app/ui/secondsplash/SecondSplashActivity;

    .line 31
    if-nez v1, :cond_23

    .line 33
    sget-object p0, Llw0;->ADMOB:Llw0;

    .line 35
    return-void

    .line 36
    :cond_23
    const-string v1, "SMC"

    .line 38
    const-string v3, "SmartConnectAdLoader.show"

    .line 40
    const/4 v4, 0x0

    .line 41
    invoke-static {p1, v1, v3, v4}, Lsp;->e(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Boolean;)Z

    .line 44
    move-result v1

    .line 45
    if-nez v1, :cond_39

    .line 47
    const-string p0, "show_blocked_vpn_down"

    .line 49
    invoke-virtual {p2, p0}, Lgg2;->c(Ljava/lang/String;)V

    .line 52
    const-string p0, "smc_show_blocked_vpn_down"

    .line 54
    invoke-virtual {p2, p0}, Lgg2;->b(Ljava/lang/String;)V

    .line 57
    return-void

    .line 58
    :cond_39
    sget-object v1, Llw0;->ADMOB:Llw0;

    .line 60
    new-instance v1, Lvn2;

    .line 62
    invoke-direct {v1, p0, p2}, Lvn2;-><init>(Lxn2;Lgg2;)V

    .line 65
    invoke-virtual {v0, v1}, Lcom/google/android/gms/ads/interstitial/InterstitialAd;->setFullScreenContentCallback(Lcom/google/android/gms/ads/FullScreenContentCallback;)V

    .line 68
    const/4 v1, 0x1

    .line 69
    invoke-virtual {v0, v1}, Lcom/google/android/gms/ads/interstitial/InterstitialAd;->setImmersiveMode(Z)V

    .line 72
    :try_start_47
    invoke-virtual {p1}, Landroid/app/Activity;->getWindow()Landroid/view/Window;

    .line 75
    move-result-object v3

    .line 76
    if-eqz v3, :cond_56

    .line 78
    invoke-virtual {v3}, Landroid/view/Window;->getDecorView()Landroid/view/View;

    .line 81
    move-result-object v3

    .line 82
    if-eqz v3, :cond_56

    .line 84
    invoke-virtual {v3}, Landroid/view/View;->cancelPendingInputEvents()V
    :try_end_56
    .catch Ljava/lang/Exception; {:try_start_47 .. :try_end_56} :catch_56

    .line 87
    :catch_56
    :cond_56
    iput-boolean v1, v2, Lcom/jimbovpn/jimbo2023/app/ui/secondsplash/SecondSplashActivity;->q0:Z

    .line 89
    iget-object v3, v2, Lcom/jimbovpn/jimbo2023/app/ui/secondsplash/SecondSplashActivity;->l0:Landroid/os/Handler;

    .line 91
    iget-object v5, v2, Lcom/jimbovpn/jimbo2023/app/ui/secondsplash/SecondSplashActivity;->n0:Lcg2;

    .line 93
    invoke-virtual {v3, v5}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V

    .line 96
    iput-boolean v1, p0, Lxn2;->f:Z

    .line 98
    :try_start_61
    invoke-virtual {v0, p1}, Lcom/google/android/gms/ads/interstitial/InterstitialAd;->show(Landroid/app/Activity;)V
    :try_end_64
    .catch Ljava/lang/Exception; {:try_start_61 .. :try_end_64} :catch_65

    .line 101
    goto :goto_7f

    .line 102
    :catch_65
    move-exception p1

    .line 103
    const/4 v0, 0x0

    .line 104
    iput-boolean v0, v2, Lcom/jimbovpn/jimbo2023/app/ui/secondsplash/SecondSplashActivity;->q0:Z

    .line 106
    iput-boolean v0, p0, Lxn2;->f:Z

    .line 108
    sget-object v0, Llw0;->ADMOB:Llw0;

    .line 110
    const-string v0, "-"

    .line 112
    const-string v1, "SMC ad.show() threw after connectAdIsShowing=true"

    .line 114
    const-string v2, "SmartConnectAdLoader"

    .line 116
    const-string v3, "show"

    .line 118
    invoke-static {v2, v3, v0, p1, v1}, Loz0;->y(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Exception;Ljava/lang/String;)V

    .line 121
    iput-object v4, p0, Lxn2;->b:Lcom/google/android/gms/ads/interstitial/InterstitialAd;

    .line 123
    const-string p0, "smc_show_exception"

    .line 125
    invoke-virtual {p2, p0}, Lgg2;->b(Ljava/lang/String;)V

    .line 128
    :goto_7f
    return-void
.end method
