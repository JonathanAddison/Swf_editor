# classes3.dex

.class public final Lvn2;
.super Lcom/google/android/gms/ads/FullScreenContentCallback;
.source "SourceFile"


# instance fields
.field public final synthetic a:I

.field public final b:Ljava/lang/Object;

.field public final c:Ljava/lang/Object;


# direct methods
.method public constructor <init>(Lcom/google/ads/mediation/AbstractAdViewAdapter;Lcom/google/android/gms/ads/mediation/MediationInterstitialListener;)V
    .registers 4

    .line 1
    const/4 v0, 0x1

    .line 2
    iput v0, p0, Lvn2;->a:I

    .line 4
    invoke-direct {p0}, Lcom/google/android/gms/ads/FullScreenContentCallback;-><init>()V

    .line 7
    iput-object p1, p0, Lvn2;->b:Ljava/lang/Object;

    .line 9
    iput-object p2, p0, Lvn2;->c:Ljava/lang/Object;

    .line 11
    return-void
.end method

.method public constructor <init>(Lxn2;Lgg2;)V
    .registers 4

    const/4 v0, 0x0

    iput v0, p0, Lvn2;->a:I

    iput-object p1, p0, Lvn2;->b:Ljava/lang/Object;

    iput-object p2, p0, Lvn2;->c:Ljava/lang/Object;

    .line 12
    invoke-direct {p0}, Lcom/google/android/gms/ads/FullScreenContentCallback;-><init>()V

    return-void
.end method


# virtual methods
.method public onAdClicked()V
    .registers 2

    .line 1
    iget v0, p0, Lvn2;->a:I

    .line 3
    packed-switch v0, :pswitch_data_18

    .line 6
    invoke-super {p0}, Lcom/google/android/gms/ads/FullScreenContentCallback;->onAdClicked()V

    .line 9
    return-void

    .line 10
    :pswitch_9  #0x0
    sget-object v0, Llw0;->ADMOB:Llw0;

    .line 12
    iget-object p0, p0, Lvn2;->b:Ljava/lang/Object;

    .line 14
    check-cast p0, Lxn2;

    .line 16
    iget-object p0, p0, Lxn2;->a:Lwd;

    .line 18
    const-string v0, "SMC"

    .line 20
    invoke-virtual {p0, v0}, Lwd;->a(Ljava/lang/String;)V

    .line 23
    return-void

    .line 24
    nop

    .line 25
    :pswitch_data_18
    .packed-switch 0x0
        :pswitch_9  #00000000
    .end packed-switch
.end method

.method public final onAdDismissedFullScreenContent()V
    .registers 4

    .line 1
    iget v0, p0, Lvn2;->a:I

    .line 3
    iget-object v1, p0, Lvn2;->b:Ljava/lang/Object;

    .line 5
    iget-object p0, p0, Lvn2;->c:Ljava/lang/Object;

    .line 7
    packed-switch v0, :pswitch_data_28

    .line 10
    check-cast p0, Lcom/google/android/gms/ads/mediation/MediationInterstitialListener;

    .line 12
    check-cast v1, Lcom/google/ads/mediation/AbstractAdViewAdapter;

    .line 14
    invoke-interface {p0, v1}, Lcom/google/android/gms/ads/mediation/MediationInterstitialListener;->onAdClosed(Lcom/google/android/gms/ads/mediation/MediationInterstitialAdapter;)V

    .line 17
    return-void

    .line 18
    :pswitch_11  #0x0
    check-cast v1, Lxn2;

    .line 20
    const/4 v0, 0x0

    .line 21
    iput-boolean v0, v1, Lxn2;->f:Z

    .line 23
    check-cast p0, Lgg2;

    .line 25
    iget-object v2, p0, Lgg2;->a:Lcom/jimbovpn/jimbo2023/app/ui/secondsplash/SecondSplashActivity;

    .line 27
    iput-boolean v0, v2, Lcom/jimbovpn/jimbo2023/app/ui/secondsplash/SecondSplashActivity;->q0:Z

    .line 29
    sget-object v0, Llw0;->ADMOB:Llw0;

    .line 31
    const/4 v0, 0x0

    .line 32
    iput-object v0, v1, Lxn2;->b:Lcom/google/android/gms/ads/interstitial/InterstitialAd;

    .line 34
    const-string v0, "smc_dismissed"

    .line 36
    invoke-virtual {p0, v0}, Lgg2;->b(Ljava/lang/String;)V

    .line 39
    return-void

    .line 40
    nop

    .line 41
    :pswitch_data_28
    .packed-switch 0x0
        :pswitch_11  #00000000
    .end packed-switch
.end method

.method public onAdFailedToShowFullScreenContent(Lcom/google/android/gms/ads/AdError;)V
    .registers 8

    .line 1
    iget v0, p0, Lvn2;->a:I

    .line 3
    packed-switch v0, :pswitch_data_68

    .line 6
    invoke-super {p0, p1}, Lcom/google/android/gms/ads/FullScreenContentCallback;->onAdFailedToShowFullScreenContent(Lcom/google/android/gms/ads/AdError;)V

    .line 9
    return-void

    .line 10
    :pswitch_9  #0x0
    const-string v0, "ErrorCode: "

    .line 12
    invoke-virtual {p1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 15
    iget-object v1, p0, Lvn2;->b:Ljava/lang/Object;

    .line 17
    check-cast v1, Lxn2;

    .line 19
    const/4 v2, 0x0

    .line 20
    iput-boolean v2, v1, Lxn2;->f:Z

    .line 22
    iget-object p0, p0, Lvn2;->c:Ljava/lang/Object;

    .line 24
    check-cast p0, Lgg2;

    .line 26
    iget-object v3, p0, Lgg2;->a:Lcom/jimbovpn/jimbo2023/app/ui/secondsplash/SecondSplashActivity;

    .line 28
    iput-boolean v2, v3, Lcom/jimbovpn/jimbo2023/app/ui/secondsplash/SecondSplashActivity;->q0:Z

    .line 30
    sget-object v2, Llw0;->ADMOB:Llw0;

    .line 32
    invoke-virtual {p1}, Lcom/google/android/gms/ads/AdError;->getCode()I

    .line 35
    invoke-virtual {p1}, Lcom/google/android/gms/ads/AdError;->getDomain()Ljava/lang/String;

    .line 38
    invoke-virtual {p1}, Lcom/google/android/gms/ads/AdError;->getMessage()Ljava/lang/String;

    .line 41
    :try_start_28
    iget-object v2, v1, Lxn2;->a:Lwd;

    .line 43
    const-string v3, "SMC"

    .line 45
    invoke-virtual {p1}, Lcom/google/android/gms/ads/AdError;->getCode()I

    .line 48
    move-result v4

    .line 49
    invoke-virtual {p1}, Lcom/google/android/gms/ads/AdError;->getMessage()Ljava/lang/String;

    .line 52
    move-result-object p1

    .line 53
    new-instance v5, Ljava/lang/StringBuilder;

    .line 55
    invoke-direct {v5, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    .line 58
    invoke-virtual {v5, v4}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    .line 61
    const-string v0, " - ErrorMessage: "

    .line 63
    invoke-virtual {v5, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 66
    invoke-virtual {v5, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 69
    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    .line 72
    move-result-object p1

    .line 73
    invoke-virtual {v2, v3, p1}, Lwd;->c(Ljava/lang/String;Ljava/lang/String;)V

    .line 76
    const/4 p1, 0x0

    .line 77
    iput-object p1, v1, Lxn2;->b:Lcom/google/android/gms/ads/interstitial/InterstitialAd;

    .line 79
    const-string p1, "smc_failed_to_show_full_screen_content"

    .line 81
    invoke-virtual {p0, p1}, Lgg2;->b(Ljava/lang/String;)V
    :try_end_53
    .catch Ljava/lang/Exception; {:try_start_28 .. :try_end_53} :catch_54

    .line 84
    goto :goto_67

    .line 85
    :catch_54
    move-exception p1

    .line 86
    sget-object v0, Llw0;->ADMOB:Llw0;

    .line 88
    const-string v0, "onAdFailedToShowFullScreenContent"

    .line 90
    const-string v1, "onAdFailedToShowFullScreenContent handling"

    .line 92
    const-string v2, "SmartConnectAdLoader"

    .line 94
    const-string v3, "show"

    .line 96
    invoke-static {v2, v3, v0, p1, v1}, Loz0;->y(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Exception;Ljava/lang/String;)V

    .line 99
    const-string p1, "smc_failed_to_show_full_screen_content_exception"

    .line 101
    invoke-virtual {p0, p1}, Lgg2;->b(Ljava/lang/String;)V

    .line 104
    :goto_67
    return-void

    .line 105
    :pswitch_data_68
    .packed-switch 0x0
        :pswitch_9  #00000000
    .end packed-switch
.end method

.method public onAdImpression()V
    .registers 2

    .line 1
    iget v0, p0, Lvn2;->a:I

    .line 3
    packed-switch v0, :pswitch_data_18

    .line 6
    invoke-super {p0}, Lcom/google/android/gms/ads/FullScreenContentCallback;->onAdImpression()V

    .line 9
    return-void

    .line 10
    :pswitch_9  #0x0
    sget-object v0, Llw0;->ADMOB:Llw0;

    .line 12
    iget-object p0, p0, Lvn2;->b:Ljava/lang/Object;

    .line 14
    check-cast p0, Lxn2;

    .line 16
    iget-object p0, p0, Lxn2;->a:Lwd;

    .line 18
    const-string v0, "SMC"

    .line 20
    invoke-virtual {p0, v0}, Lwd;->d(Ljava/lang/String;)V

    .line 23
    return-void

    .line 24
    nop

    .line 25
    :pswitch_data_18
    .packed-switch 0x0
        :pswitch_9  #00000000
    .end packed-switch
.end method

.method public final onAdShowedFullScreenContent()V
    .registers 3

    .line 1
    iget v0, p0, Lvn2;->a:I

    .line 3
    iget-object v1, p0, Lvn2;->b:Ljava/lang/Object;

    .line 5
    packed-switch v0, :pswitch_data_1e

    .line 8
    iget-object p0, p0, Lvn2;->c:Ljava/lang/Object;

    .line 10
    check-cast p0, Lcom/google/android/gms/ads/mediation/MediationInterstitialListener;

    .line 12
    check-cast v1, Lcom/google/ads/mediation/AbstractAdViewAdapter;

    .line 14
    invoke-interface {p0, v1}, Lcom/google/android/gms/ads/mediation/MediationInterstitialListener;->onAdOpened(Lcom/google/android/gms/ads/mediation/MediationInterstitialAdapter;)V

    .line 17
    return-void

    .line 18
    :pswitch_11  #0x0
    sget-object p0, Llw0;->ADMOB:Llw0;

    .line 20
    check-cast v1, Lxn2;

    .line 22
    iget-object p0, v1, Lxn2;->a:Lwd;

    .line 24
    const-string v0, "SMC"

    .line 26
    invoke-virtual {p0, v0}, Lwd;->f(Ljava/lang/String;)V

    .line 29
    return-void

    .line 30
    nop

    .line 31
    :pswitch_data_1e
    .packed-switch 0x0
        :pswitch_11  #00000000
    .end packed-switch
.end method
