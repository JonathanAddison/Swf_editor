# classes3.dex

.class public final Lpd0;
.super Lcom/google/android/gms/ads/rewardedinterstitial/RewardedInterstitialAdLoadCallback;
.source "SourceFile"


# instance fields
.field public final synthetic a:I

.field public final synthetic b:Lol;


# direct methods
.method public synthetic constructor <init>(Lol;I)V
    .registers 3

    .line 1
    iput p2, p0, Lpd0;->a:I

    iput-object p1, p0, Lpd0;->b:Lol;

    invoke-direct {p0}, Lcom/google/android/gms/ads/rewardedinterstitial/RewardedInterstitialAdLoadCallback;-><init>()V

    return-void
.end method


# virtual methods
.method public final onAdFailedToLoad(Lcom/google/android/gms/ads/LoadAdError;)V
    .registers 5

    .line 1
    iget v0, p0, Lpd0;->a:I

    .line 3
    const/4 v1, 0x0

    .line 4
    iget-object p0, p0, Lpd0;->b:Lol;

    .line 6
    invoke-virtual {p1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 9
    packed-switch v0, :pswitch_data_4c

    .line 12
    check-cast p0, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;

    .line 14
    const-string v0, "loadRewardInterstitialDisconnect"

    .line 16
    const-string v2, "Reward"

    .line 18
    invoke-static {p0, v0, v2, p1}, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->H(Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;Ljava/lang/String;Ljava/lang/String;Lcom/google/android/gms/ads/LoadAdError;)V

    .line 21
    iput-object v1, p0, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->w3:Lcom/google/android/gms/ads/rewardedinterstitial/RewardedInterstitialAd;

    .line 23
    iget-object p1, p0, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->G0:Lbo0;

    .line 25
    if-eqz p1, :cond_24

    .line 27
    iget-object p1, p1, Lbo0;->f:Ljava/lang/Object;

    .line 29
    check-cast p1, Lcom/jimbovpn/jimbo2023/app/ui/cv/TextViewRegular;

    .line 31
    const v0, 0x7f1301a8

    .line 34
    invoke-virtual {p1, v0}, Landroid/widget/TextView;->setText(I)V

    .line 37
    :cond_24
    iget-object p1, p0, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->G0:Lbo0;

    .line 39
    if-eqz p1, :cond_32

    .line 41
    iget-object p1, p1, Lbo0;->g:Ljava/lang/Object;

    .line 43
    check-cast p1, Lcom/jimbovpn/jimbo2023/app/ui/cv/TextViewBold;

    .line 45
    const v0, 0x7f1301a9

    .line 48
    invoke-virtual {p1, v0}, Landroid/widget/TextView;->setText(I)V

    .line 51
    :cond_32
    iget-object p0, p0, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->F0:Lro;

    .line 53
    if-eqz p0, :cond_3a

    .line 55
    const/4 p1, 0x1

    .line 56
    invoke-virtual {p0, p1}, Lro;->setCancelable(Z)V

    .line 59
    :cond_3a
    return-void

    .line 60
    :pswitch_3b  #0x0
    invoke-virtual {p1}, Lcom/google/android/gms/ads/AdError;->getDomain()Ljava/lang/String;

    .line 63
    invoke-virtual {p1}, Lcom/google/android/gms/ads/AdError;->getCode()I

    .line 66
    invoke-virtual {p1}, Lcom/google/android/gms/ads/AdError;->getMessage()Ljava/lang/String;

    .line 69
    check-cast p0, Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;

    .line 71
    iput-object v1, p0, Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;->a0:Lcom/google/android/gms/ads/rewardedinterstitial/RewardedInterstitialAd;

    .line 73
    invoke-virtual {p0}, Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;->A()V

    .line 76
    return-void

    .line 77
    :pswitch_data_4c
    .packed-switch 0x0
        :pswitch_3b  #00000000
    .end packed-switch
.end method

.method public final onAdLoaded(Ljava/lang/Object;)V
    .registers 7

    .line 1
    iget v0, p0, Lpd0;->a:I

    .line 3
    iget-object p0, p0, Lpd0;->b:Lol;

    .line 5
    const/4 v1, 0x1

    .line 6
    packed-switch v0, :pswitch_data_ca

    .line 9
    check-cast p1, Lcom/google/android/gms/ads/rewardedinterstitial/RewardedInterstitialAd;

    .line 11
    invoke-virtual {p1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 14
    check-cast p0, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;

    .line 16
    iget-object v0, p0, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->F0:Lro;

    .line 18
    const-string v2, "loadRewardInterstitialDisconnect"

    .line 20
    const-string v3, "Reward"

    .line 22
    if-eqz v0, :cond_26

    .line 24
    invoke-virtual {v0}, Landroid/app/Dialog;->isShowing()Z

    .line 27
    move-result v0

    .line 28
    if-nez v0, :cond_26

    .line 30
    const-string p1, "deferShow"

    .line 32
    const-string v0, "reward dialog not showing"

    .line 34
    invoke-virtual {p0, v2, p1, v3, v0}, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->u1(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 37
    goto/16 :goto_b3

    .line 39
    :cond_26
    invoke-virtual {p1}, Lcom/google/android/gms/ads/rewardedinterstitial/RewardedInterstitialAd;->getResponseInfo()Lcom/google/android/gms/ads/ResponseInfo;

    .line 42
    move-result-object v0

    .line 43
    invoke-virtual {v0}, Lcom/google/android/gms/ads/ResponseInfo;->getMediationAdapterClassName()Ljava/lang/String;

    .line 46
    move-result-object v0

    .line 47
    const-string v4, "adapter="

    .line 49
    invoke-static {v4, v0}, Ld30;->i(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    .line 52
    move-result-object v0

    .line 53
    const-string v4, "onAdLoaded"

    .line 55
    invoke-virtual {p0, v2, v4, v3, v0}, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->u1(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 58
    iput-object p1, p0, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->w3:Lcom/google/android/gms/ads/rewardedinterstitial/RewardedInterstitialAd;

    .line 60
    new-instance v0, Lyh1;

    .line 62
    invoke-direct {v0, v1, p0}, Lyh1;-><init>(ILcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;)V

    .line 65
    invoke-virtual {p1, v0}, Lcom/google/android/gms/ads/rewardedinterstitial/RewardedInterstitialAd;->setFullScreenContentCallback(Lcom/google/android/gms/ads/FullScreenContentCallback;)V

    .line 68
    iget-object p1, p0, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->w3:Lcom/google/android/gms/ads/rewardedinterstitial/RewardedInterstitialAd;

    .line 70
    const-string v0, "showRewardInterstitial"

    .line 72
    if-eqz p1, :cond_7d

    .line 74
    iget-object p1, p0, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->F0:Lro;

    .line 76
    if-eqz p1, :cond_7d

    .line 78
    invoke-virtual {p1}, Landroid/app/Dialog;->isShowing()Z

    .line 81
    move-result p1

    .line 82
    if-ne p1, v1, :cond_7d

    .line 84
    invoke-static {p0}, Ld30;->d(Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;)Ljava/lang/Object;

    .line 87
    move-result-object p1

    .line 88
    check-cast p1, Ljava/lang/Boolean;

    .line 90
    invoke-static {p0, v3, v0, p1}, Lsp;->e(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Boolean;)Z

    .line 93
    move-result p1

    .line 94
    if-nez p1, :cond_6e

    .line 96
    const-string p1, "blockedVpnDown"

    .line 98
    const-string v1, "forceByVpn vpn_down → skip show, cache kept"

    .line 100
    invoke-virtual {p0, v0, p1, v3, v1}, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->u1(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 103
    iget-object p1, p0, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->F0:Lro;

    .line 105
    if-eqz p1, :cond_ac

    .line 107
    invoke-virtual {p1}, Lro;->cancel()V

    .line 110
    goto :goto_ac

    .line 111
    :cond_6e
    const-string p1, "show"

    .line 113
    const-string v1, "presenting ad"

    .line 115
    invoke-virtual {p0, v0, p1, v3, v1}, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->u1(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 118
    iget-object p1, p0, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->w3:Lcom/google/android/gms/ads/rewardedinterstitial/RewardedInterstitialAd;

    .line 120
    if-eqz p1, :cond_ac

    .line 122
    invoke-virtual {p1, p0, p0}, Lcom/google/android/gms/ads/rewardedinterstitial/RewardedInterstitialAd;->show(Landroid/app/Activity;Lcom/google/android/gms/ads/OnUserEarnedRewardListener;)V

    .line 125
    goto :goto_ac

    .line 126
    :cond_7d
    iget-object p1, p0, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->w3:Lcom/google/android/gms/ads/rewardedinterstitial/RewardedInterstitialAd;

    .line 128
    if-eqz p1, :cond_82

    .line 130
    goto :goto_83

    .line 131
    :cond_82
    const/4 v1, 0x0

    .line 132
    :goto_83
    iget-object p1, p0, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->F0:Lro;

    .line 134
    if-eqz p1, :cond_90

    .line 136
    invoke-virtual {p1}, Landroid/app/Dialog;->isShowing()Z

    .line 139
    move-result p1

    .line 140
    invoke-static {p1}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    .line 143
    move-result-object p1

    .line 144
    goto :goto_91

    .line 145
    :cond_90
    const/4 p1, 0x0

    .line 146
    :goto_91
    new-instance v2, Ljava/lang/StringBuilder;

    .line 148
    const-string v4, "hasAd="

    .line 150
    invoke-direct {v2, v4}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    .line 153
    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    .line 156
    const-string v1, " rewardDialog="

    .line 158
    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 161
    invoke-virtual {v2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    .line 164
    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    .line 167
    move-result-object p1

    .line 168
    const-string v1, "notReady"

    .line 170
    invoke-virtual {p0, v0, v1, v3, p1}, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->u1(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 173
    :cond_ac
    :goto_ac
    iget-object p0, p0, Lcom/jimbovpn/jimbo2023/app/ui/home/MainActivity;->F0:Lro;

    .line 175
    if-eqz p0, :cond_b3

    .line 177
    invoke-virtual {p0}, Lro;->cancel()V

    .line 180
    :cond_b3
    :goto_b3
    return-void

    .line 181
    :pswitch_b4  #0x0
    check-cast p1, Lcom/google/android/gms/ads/rewardedinterstitial/RewardedInterstitialAd;

    .line 183
    invoke-virtual {p1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 186
    check-cast p0, Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;

    .line 188
    iput-object p1, p0, Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;->a0:Lcom/google/android/gms/ads/rewardedinterstitial/RewardedInterstitialAd;

    .line 190
    new-instance v0, Lod0;

    .line 192
    invoke-direct {v0, p0, v1}, Lod0;-><init>(Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;I)V

    .line 195
    invoke-virtual {p1, v0}, Lcom/google/android/gms/ads/rewardedinterstitial/RewardedInterstitialAd;->setFullScreenContentCallback(Lcom/google/android/gms/ads/FullScreenContentCallback;)V

    .line 198
    invoke-virtual {p0}, Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;->A()V

    .line 201
    return-void

    .line 202
    nop

    .line 203
    :pswitch_data_ca
    .packed-switch 0x0
        :pswitch_b4  #00000000
    .end packed-switch
.end method
