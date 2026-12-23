# classes3.dex

.class public final Lcz;
.super Lcom/google/android/gms/ads/FullScreenContentCallback;
.source "SourceFile"


# instance fields
.field public final synthetic a:I

.field public final synthetic b:Ljava/lang/Object;


# direct methods
.method public synthetic constructor <init>(Ljava/lang/Object;I)V
    .registers 3

    .line 1
    iput p2, p0, Lcz;->a:I

    iput-object p1, p0, Lcz;->b:Ljava/lang/Object;

    invoke-direct {p0}, Lcom/google/android/gms/ads/FullScreenContentCallback;-><init>()V

    return-void
.end method


# virtual methods
.method public onAdClicked()V
    .registers 2

    .line 1
    iget v0, p0, Lcz;->a:I

    .line 3
    packed-switch v0, :pswitch_data_1a

    .line 6
    invoke-super {p0}, Lcom/google/android/gms/ads/FullScreenContentCallback;->onAdClicked()V

    .line 9
    return-void

    .line 10
    :pswitch_9  #0x1
    sget-object v0, Llw0;->ADMOB:Llw0;

    .line 12
    iget-object p0, p0, Lcz;->b:Ljava/lang/Object;

    .line 14
    check-cast p0, Lao2;

    .line 16
    invoke-virtual {p0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 19
    iget-object p0, p0, Lao2;->b:Lwd;

    .line 21
    const-string v0, "SMD"

    .line 23
    invoke-virtual {p0, v0}, Lwd;->a(Ljava/lang/String;)V

    .line 26
    return-void

    .line 27
    :pswitch_data_1a
    .packed-switch 0x1
        :pswitch_9  #00000001
    .end packed-switch
.end method

.method public final onAdDismissedFullScreenContent()V
    .registers 2

    .line 1
    iget v0, p0, Lcz;->a:I

    .line 3
    iget-object p0, p0, Lcz;->b:Ljava/lang/Object;

    .line 5
    packed-switch v0, :pswitch_data_30

    .line 8
    sget-object v0, Llw0;->ADMOB:Llw0;

    .line 10
    check-cast p0, Lao2;

    .line 12
    invoke-virtual {p0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 15
    const-string p0, "shown_dismissed"

    .line 17
    const-string v0, "SmartDisconnectAdLoader"

    .line 19
    invoke-static {p0, v0}, Lz60;->a(Ljava/lang/String;Ljava/lang/String;)V

    .line 22
    invoke-static {p0, v0}, Lz60;->f(Ljava/lang/String;Ljava/lang/String;)V

    .line 25
    new-instance p0, Lda2;

    .line 27
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 30
    sget-object v0, Lba2;->a:Lc12;

    .line 32
    invoke-virtual {v0, p0}, Lc12;->onNext(Ljava/lang/Object;)V

    .line 35
    return-void

    .line 36
    :pswitch_23  #0x0
    check-cast p0, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;

    .line 38
    const/4 v0, 0x0

    .line 39
    iput-object v0, p0, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->a0:Lcom/google/android/gms/ads/interstitial/InterstitialAd;

    .line 41
    invoke-virtual {p0}, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->C()V

    .line 44
    invoke-virtual {p0}, Landroid/app/Activity;->finish()V

    .line 47
    return-void

    .line 48
    nop

    .line 49
    :pswitch_data_30
    .packed-switch 0x0
        :pswitch_23  #00000000
    .end packed-switch
.end method

.method public final onAdFailedToShowFullScreenContent(Lcom/google/android/gms/ads/AdError;)V
    .registers 6

    .line 1
    iget v0, p0, Lcz;->a:I

    .line 3
    iget-object p0, p0, Lcz;->b:Ljava/lang/Object;

    .line 5
    invoke-virtual {p1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 8
    packed-switch v0, :pswitch_data_9a

    .line 11
    sget-object v0, Llw0;->ADMOB:Llw0;

    .line 13
    check-cast p0, Lao2;

    .line 15
    invoke-virtual {p0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 18
    invoke-virtual {p1}, Lcom/google/android/gms/ads/AdError;->getCode()I

    .line 21
    invoke-virtual {p1}, Lcom/google/android/gms/ads/AdError;->getDomain()Ljava/lang/String;

    .line 24
    invoke-virtual {p1}, Lcom/google/android/gms/ads/AdError;->getMessage()Ljava/lang/String;

    .line 27
    iget-object p0, p0, Lao2;->b:Lwd;

    .line 29
    invoke-virtual {p1}, Lcom/google/android/gms/ads/AdError;->getCode()I

    .line 32
    move-result v0

    .line 33
    invoke-virtual {p1}, Lcom/google/android/gms/ads/AdError;->getMessage()Ljava/lang/String;

    .line 36
    move-result-object p1

    .line 37
    new-instance v1, Ljava/lang/StringBuilder;

    .line 39
    const-string v2, "ErrorCode: "

    .line 41
    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    .line 44
    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    .line 47
    const-string v0, " - ErrorMessage: "

    .line 49
    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 52
    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 55
    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    .line 58
    move-result-object p1

    .line 59
    const-string v0, "SMD"

    .line 61
    invoke-virtual {p0, v0, p1}, Lwd;->c(Ljava/lang/String;Ljava/lang/String;)V

    .line 64
    const-string p0, "shown_failed"

    .line 66
    const-string p1, "SmartDisconnectAdLoader"

    .line 68
    invoke-static {p0, p1}, Lz60;->a(Ljava/lang/String;Ljava/lang/String;)V

    .line 71
    invoke-static {p0, p1}, Lz60;->f(Ljava/lang/String;Ljava/lang/String;)V

    .line 74
    new-instance p0, Lda2;

    .line 76
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 79
    sget-object p1, Lba2;->a:Lc12;

    .line 81
    invoke-virtual {p1, p0}, Lc12;->onNext(Ljava/lang/Object;)V

    .line 84
    return-void

    .line 85
    :pswitch_54  #0x0
    invoke-virtual {p1}, Lcom/google/android/gms/ads/AdError;->getDomain()Ljava/lang/String;

    .line 88
    move-result-object v0

    .line 89
    invoke-virtual {p1}, Lcom/google/android/gms/ads/AdError;->getCode()I

    .line 92
    move-result v1

    .line 93
    invoke-virtual {p1}, Lcom/google/android/gms/ads/AdError;->getMessage()Ljava/lang/String;

    .line 96
    move-result-object p1

    .line 97
    new-instance v2, Ljava/lang/StringBuilder;

    .line 99
    const-string v3, "domain: "

    .line 101
    invoke-direct {v2, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    .line 104
    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 107
    const-string v0, ", code: "

    .line 109
    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 112
    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    .line 115
    const-string v0, ", message: "

    .line 117
    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 120
    invoke-virtual {v2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 123
    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    .line 126
    move-result-object p1

    .line 127
    sget-object v0, Llw0;->ADMOB:Llw0;

    .line 129
    check-cast p0, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;

    .line 131
    iget-object v0, p0, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->U:Ljava/lang/String;

    .line 133
    const-string v1, "onAdFailedToShowFullScreenContent! "

    .line 135
    invoke-virtual {v1, p1}, Ljava/lang/String;->concat(Ljava/lang/String;)Ljava/lang/String;

    .line 138
    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 141
    const/4 p1, 0x0

    .line 142
    iput-object p1, p0, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->a0:Lcom/google/android/gms/ads/interstitial/InterstitialAd;

    .line 144
    const/4 p1, 0x1

    .line 145
    iput-boolean p1, p0, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->W:Z

    .line 147
    invoke-virtual {p0}, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->C()V

    .line 150
    invoke-virtual {p0}, Landroid/app/Activity;->finish()V

    .line 153
    return-void

    .line 154
    nop

    .line 155
    :pswitch_data_9a
    .packed-switch 0x0
        :pswitch_54  #00000000
    .end packed-switch
.end method

.method public onAdImpression()V
    .registers 2

    .line 1
    iget v0, p0, Lcz;->a:I

    .line 3
    packed-switch v0, :pswitch_data_1a

    .line 6
    invoke-super {p0}, Lcom/google/android/gms/ads/FullScreenContentCallback;->onAdImpression()V

    .line 9
    return-void

    .line 10
    :pswitch_9  #0x1
    sget-object v0, Llw0;->ADMOB:Llw0;

    .line 12
    iget-object p0, p0, Lcz;->b:Ljava/lang/Object;

    .line 14
    check-cast p0, Lao2;

    .line 16
    invoke-virtual {p0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 19
    iget-object p0, p0, Lao2;->b:Lwd;

    .line 21
    const-string v0, "SMD"

    .line 23
    invoke-virtual {p0, v0}, Lwd;->d(Ljava/lang/String;)V

    .line 26
    return-void

    .line 27
    :pswitch_data_1a
    .packed-switch 0x1
        :pswitch_9  #00000001
    .end packed-switch
.end method

.method public onAdShowedFullScreenContent()V
    .registers 2

    .line 1
    iget v0, p0, Lcz;->a:I

    .line 3
    packed-switch v0, :pswitch_data_1a

    .line 6
    invoke-super {p0}, Lcom/google/android/gms/ads/FullScreenContentCallback;->onAdShowedFullScreenContent()V

    .line 9
    return-void

    .line 10
    :pswitch_9  #0x1
    sget-object v0, Llw0;->ADMOB:Llw0;

    .line 12
    iget-object p0, p0, Lcz;->b:Ljava/lang/Object;

    .line 14
    check-cast p0, Lao2;

    .line 16
    invoke-virtual {p0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 19
    iget-object p0, p0, Lao2;->b:Lwd;

    .line 21
    const-string v0, "SMD"

    .line 23
    invoke-virtual {p0, v0}, Lwd;->f(Ljava/lang/String;)V

    .line 26
    return-void

    .line 27
    :pswitch_data_1a
    .packed-switch 0x1
        :pswitch_9  #00000001
    .end packed-switch
.end method
