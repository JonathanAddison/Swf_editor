# classes3.dex

.class public final Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;
.super Lb01;
.source "SourceFile"

# interfaces
.implements Lcom/google/android/gms/ads/OnUserEarnedRewardListener;


# static fields
.field public static final synthetic b0:I


# instance fields
.field public final U:Ljava/lang/String;

.field public V:Lf3;

.field public W:Z

.field public X:Z

.field public final Y:Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity$vpnStopReceiver$1;

.field public Z:Lcom/google/android/gms/ads/interstitial/InterstitialAd;

.field public a0:Lcom/google/android/gms/ads/rewardedinterstitial/RewardedInterstitialAd;


# direct methods
.method public constructor <init>()V
    .registers 2

    .line 1
    const/4 v0, 0x2

    .line 2
    invoke-direct {p0, v0}, Lb01;-><init>(I)V

    .line 5
    const-string v0, "DisConnectingActivity"

    .line 7
    iput-object v0, p0, Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;->U:Ljava/lang/String;

    .line 9
    new-instance v0, Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity$vpnStopReceiver$1;

    .line 11
    invoke-direct {v0, p0}, Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity$vpnStopReceiver$1;-><init>(Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;)V

    .line 14
    iput-object v0, p0, Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;->Y:Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity$vpnStopReceiver$1;

    .line 16
    return-void
.end method


# virtual methods
.method public final A()V
    .registers 4

    .line 1
    :try_start_0
    const-string v0, "connectivity"

    .line 3
    invoke-virtual {p0, v0}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    .line 6
    move-result-object v0

    .line 7
    instance-of v1, v0, Landroid/net/ConnectivityManager;

    .line 9
    if-eqz v1, :cond_d

    .line 11
    check-cast v0, Landroid/net/ConnectivityManager;

    .line 13
    goto :goto_e

    .line 14
    :cond_d
    const/4 v0, 0x0

    .line 15
    :goto_e
    if-nez v0, :cond_11

    .line 17
    goto :goto_7a

    .line 18
    :cond_11
    invoke-virtual {v0}, Landroid/net/ConnectivityManager;->getActiveNetwork()Landroid/net/Network;

    .line 21
    move-result-object v1

    .line 22
    if-nez v1, :cond_18

    .line 24
    goto :goto_7a

    .line 25
    :cond_18
    invoke-virtual {v0, v1}, Landroid/net/ConnectivityManager;->getNetworkCapabilities(Landroid/net/Network;)Landroid/net/NetworkCapabilities;

    .line 28
    move-result-object v0

    .line 29
    if-nez v0, :cond_1f

    .line 31
    goto :goto_7a

    .line 32
    :cond_1f
    const/4 v1, 0x0

    .line 33
    invoke-virtual {v0, v1}, Landroid/net/NetworkCapabilities;->hasTransport(I)Z

    .line 36
    move-result v2

    .line 37
    if-nez v2, :cond_34

    .line 39
    const/4 v2, 0x1

    .line 40
    invoke-virtual {v0, v2}, Landroid/net/NetworkCapabilities;->hasTransport(I)Z

    .line 43
    move-result v2

    .line 44
    if-nez v2, :cond_34

    .line 46
    const/4 v2, 0x4

    .line 47
    invoke-virtual {v0, v2}, Landroid/net/NetworkCapabilities;->hasTransport(I)Z

    .line 50
    move-result v0
    :try_end_32
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_32} :catch_7a

    .line 51
    if-eqz v0, :cond_7a

    .line 53
    :cond_34
    :try_start_34
    iget-object v0, p0, Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;->V:Lf3;

    .line 55
    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 58
    iget-object v0, v0, Lf3;->d:Ljava/lang/Object;

    .line 60
    check-cast v0, Landroid/widget/TextView;

    .line 62
    const v2, 0x7f1301f9

    .line 65
    invoke-virtual {p0, v2}, Landroid/content/Context;->getString(I)Ljava/lang/String;

    .line 68
    move-result-object v2

    .line 69
    invoke-virtual {v0, v2}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 72
    iget-object v0, p0, Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;->V:Lf3;

    .line 74
    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 77
    iget-object v0, v0, Lf3;->t:Ljava/lang/Object;

    .line 79
    check-cast v0, Landroid/widget/ProgressBar;

    .line 81
    const/16 v2, 0x8

    .line 83
    invoke-virtual {v0, v2}, Landroid/view/View;->setVisibility(I)V

    .line 86
    iget-object v0, p0, Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;->V:Lf3;

    .line 88
    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 91
    iget-object v0, v0, Lf3;->r:Ljava/lang/Object;

    .line 93
    check-cast v0, Lcom/jimbovpn/jimbo2023/app/ui/cv/ButtonRegular;

    .line 95
    invoke-virtual {v0, v1}, Landroid/view/View;->setVisibility(I)V

    .line 98
    iget-object v0, p0, Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;->V:Lf3;

    .line 100
    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 103
    iget-object v0, v0, Lf3;->r:Ljava/lang/Object;

    .line 105
    check-cast v0, Lcom/jimbovpn/jimbo2023/app/ui/cv/ButtonRegular;

    .line 107
    const/high16 v1, -0x10000

    .line 109
    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setTextColor(I)V
    :try_end_6f
    .catch Ljava/lang/Exception; {:try_start_34 .. :try_end_6f} :catch_70

    .line 112
    return-void

    .line 113
    :catch_70
    move-exception v0

    .line 114
    const-string v1, "changeStateToCanDisConnect"

    .line 116
    const-string v2, ""

    .line 118
    iget-object p0, p0, Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;->U:Ljava/lang/String;

    .line 120
    invoke-static {p0, v1, v0, v2}, Loz0;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Exception;Ljava/lang/String;)V

    .line 123
    :catch_7a
    :cond_7a
    :goto_7a
    return-void
.end method

.method public final B(Ljava/lang/String;)V
    .registers 5

    .line 1
    iget-boolean p1, p0, Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;->W:Z

    .line 3
    if-nez p1, :cond_9a

    .line 5
    invoke-virtual {p0}, Landroid/app/Activity;->isFinishing()Z

    .line 8
    move-result p1

    .line 9
    if-nez p1, :cond_9a

    .line 11
    invoke-virtual {p0}, Landroid/app/Activity;->isDestroyed()Z

    .line 14
    move-result p1

    .line 15
    if-eqz p1, :cond_12

    .line 17
    goto/16 :goto_9a

    .line 19
    :cond_12
    const/4 p1, 0x1

    .line 20
    iput-boolean p1, p0, Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;->W:Z

    .line 22
    sget-object v0, Llw0;->ADMOB:Llw0;

    .line 24
    iget-object v0, p0, Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;->U:Ljava/lang/String;

    .line 26
    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 29
    invoke-static {}, Lvo;->b()Lb4;

    .line 32
    move-result-object v0

    .line 33
    iget-boolean v0, v0, Lb4;->l:Z

    .line 35
    if-eqz v0, :cond_56

    .line 37
    invoke-static {}, Lvo;->b()Lb4;

    .line 40
    move-result-object v0

    .line 41
    iget-object v0, v0, Lb4;->m:Ljava/lang/String;

    .line 43
    invoke-virtual {v0}, Ljava/lang/String;->length()I

    .line 46
    move-result v0

    .line 47
    if-lez v0, :cond_56

    .line 49
    invoke-static {p0}, Ljv;->F(Landroid/content/Context;)Z

    .line 52
    move-result p1

    .line 53
    if-eqz p1, :cond_3a

    .line 55
    invoke-virtual {p0}, Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;->A()V

    .line 58
    return-void

    .line 59
    :cond_3a
    invoke-static {}, Lvo;->b()Lb4;

    .line 62
    move-result-object p1

    .line 63
    iget-object p1, p1, Lb4;->m:Ljava/lang/String;

    .line 65
    new-instance v0, Lcom/google/android/gms/ads/admanager/AdManagerAdRequest$Builder;

    .line 67
    invoke-direct {v0}, Lcom/google/android/gms/ads/admanager/AdManagerAdRequest$Builder;-><init>()V

    .line 70
    invoke-virtual {v0}, Lcom/google/android/gms/ads/admanager/AdManagerAdRequest$Builder;->build()Lcom/google/android/gms/ads/admanager/AdManagerAdRequest;

    .line 73
    move-result-object v0

    .line 74
    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 77
    new-instance v1, Lpd0;

    .line 79
    const/4 v2, 0x0

    .line 80
    invoke-direct {v1, p0, v2}, Lpd0;-><init>(Lol;I)V

    .line 83
    invoke-static {p0, p1, v0, v1}, Lcom/google/android/gms/ads/rewardedinterstitial/RewardedInterstitialAd;->load(Landroid/content/Context;Ljava/lang/String;Lcom/google/android/gms/ads/admanager/AdManagerAdRequest;Lcom/google/android/gms/ads/rewardedinterstitial/RewardedInterstitialAdLoadCallback;)V

    .line 86
    return-void

    .line 87
    :cond_56
    invoke-static {}, Lvo;->b()Lb4;

    .line 90
    move-result-object v0

    .line 91
    iget-boolean v0, v0, Lb4;->h:Z

    .line 93
    if-eqz v0, :cond_97

    .line 95
    invoke-static {}, Lvo;->b()Lb4;

    .line 98
    move-result-object v0

    .line 99
    iget-object v0, v0, Lb4;->i:Ljava/lang/String;

    .line 101
    invoke-virtual {v0}, Ljava/lang/String;->length()I

    .line 104
    move-result v0

    .line 105
    if-lez v0, :cond_97

    .line 107
    invoke-static {p0}, Ljv;->F(Landroid/content/Context;)Z

    .line 110
    move-result v0

    .line 111
    if-eqz v0, :cond_74

    .line 113
    invoke-virtual {p0}, Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;->A()V

    .line 116
    return-void

    .line 117
    :cond_74
    invoke-static {}, Lvo;->b()Lb4;

    .line 120
    move-result-object v0

    .line 121
    iget-object v0, v0, Lb4;->i:Ljava/lang/String;

    .line 123
    invoke-static {v0}, Lsr2;->E0(Ljava/lang/CharSequence;)Ljava/lang/CharSequence;

    .line 126
    move-result-object v0

    .line 127
    invoke-virtual {v0}, Ljava/lang/Object;->toString()Ljava/lang/String;

    .line 130
    move-result-object v0

    .line 131
    new-instance v1, Lcom/google/android/gms/ads/admanager/AdManagerAdRequest$Builder;

    .line 133
    invoke-direct {v1}, Lcom/google/android/gms/ads/admanager/AdManagerAdRequest$Builder;-><init>()V

    .line 136
    invoke-virtual {v1}, Lcom/google/android/gms/ads/admanager/AdManagerAdRequest$Builder;->build()Lcom/google/android/gms/ads/admanager/AdManagerAdRequest;

    .line 139
    move-result-object v1

    .line 140
    invoke-virtual {v1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 143
    new-instance v2, Ldz;

    .line 145
    invoke-direct {v2, p0, p1}, Ldz;-><init>(Lol;I)V

    .line 148
    invoke-static {p0, v0, v1, v2}, Lcom/google/android/gms/ads/interstitial/InterstitialAd;->load(Landroid/content/Context;Ljava/lang/String;Lcom/google/android/gms/ads/AdRequest;Lcom/google/android/gms/ads/interstitial/InterstitialAdLoadCallback;)V

    .line 151
    return-void

    .line 152
    :cond_97
    invoke-virtual {p0}, Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;->A()V

    .line 155
    :cond_9a
    :goto_9a
    return-void
.end method

.method public final onCreate(Landroid/os/Bundle;)V
    .registers 12

    .line 1
    invoke-super {p0, p1}, Lb01;->onCreate(Landroid/os/Bundle;)V

    .line 4
    invoke-static {p0}, Lx7;->a(Lol;)V

    .line 7
    invoke-virtual {p0}, Landroid/app/Activity;->getLayoutInflater()Landroid/view/LayoutInflater;

    .line 10
    move-result-object p1

    .line 11
    const v0, 0x7f0d001f

    .line 14
    const/4 v1, 0x0

    .line 15
    const/4 v2, 0x0

    .line 16
    invoke-virtual {p1, v0, v1, v2}, Landroid/view/LayoutInflater;->inflate(ILandroid/view/ViewGroup;Z)Landroid/view/View;

    .line 19
    move-result-object p1

    .line 20
    const v0, 0x7f0a004c

    .line 23
    invoke-static {p1, v0}, Lx70;->o(Landroid/view/View;I)Landroid/view/View;

    .line 26
    move-result-object v1

    .line 27
    move-object v5, v1

    .line 28
    check-cast v5, Landroid/widget/FrameLayout;

    .line 30
    if-eqz v5, :cond_106

    .line 32
    const v0, 0x7f0a008e

    .line 35
    invoke-static {p1, v0}, Lx70;->o(Landroid/view/View;I)Landroid/view/View;

    .line 38
    move-result-object v1

    .line 39
    move-object v6, v1

    .line 40
    check-cast v6, Landroid/widget/ImageButton;

    .line 42
    if-eqz v6, :cond_106

    .line 44
    const v0, 0x7f0a0095

    .line 47
    invoke-static {p1, v0}, Lx70;->o(Landroid/view/View;I)Landroid/view/View;

    .line 50
    move-result-object v1

    .line 51
    move-object v7, v1

    .line 52
    check-cast v7, Lcom/jimbovpn/jimbo2023/app/ui/cv/ButtonRegular;

    .line 54
    if-eqz v7, :cond_106

    .line 56
    const v0, 0x7f0a021d

    .line 59
    invoke-static {p1, v0}, Lx70;->o(Landroid/view/View;I)Landroid/view/View;

    .line 62
    move-result-object v1

    .line 63
    move-object v8, v1

    .line 64
    check-cast v8, Landroid/widget/ProgressBar;

    .line 66
    if-eqz v8, :cond_106

    .line 68
    const v0, 0x7f0a02c6

    .line 71
    invoke-static {p1, v0}, Lx70;->o(Landroid/view/View;I)Landroid/view/View;

    .line 74
    move-result-object v1

    .line 75
    check-cast v1, Landroid/widget/TextView;

    .line 77
    if-eqz v1, :cond_106

    .line 79
    const v0, 0x7f0a02c7

    .line 82
    invoke-static {p1, v0}, Lx70;->o(Landroid/view/View;I)Landroid/view/View;

    .line 85
    move-result-object v1

    .line 86
    move-object v9, v1

    .line 87
    check-cast v9, Landroid/widget/TextView;

    .line 89
    if-eqz v9, :cond_106

    .line 91
    new-instance v3, Lf3;

    .line 93
    move-object v4, p1

    .line 94
    check-cast v4, Landroidx/appcompat/widget/LinearLayoutCompat;

    .line 96
    invoke-direct/range {v3 .. v9}, Lf3;-><init>(Landroidx/appcompat/widget/LinearLayoutCompat;Landroid/widget/FrameLayout;Landroid/widget/ImageButton;Lcom/jimbovpn/jimbo2023/app/ui/cv/ButtonRegular;Landroid/widget/ProgressBar;Landroid/widget/TextView;)V

    .line 99
    iput-object v3, p0, Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;->V:Lf3;

    .line 101
    invoke-virtual {p0, v4}, Lr8;->setContentView(Landroid/view/View;)V

    .line 104
    sget-object p1, Llw0;->ADMOB:Llw0;

    .line 106
    invoke-static {}, Lvo;->b()Lb4;

    .line 109
    move-result-object p1

    .line 110
    iget-boolean p1, p1, Lb4;->h:Z

    .line 112
    if-eqz p1, :cond_7b

    .line 114
    invoke-static {}, Lvo;->b()Lb4;

    .line 117
    move-result-object p1

    .line 118
    iget-object p1, p1, Lb4;->i:Ljava/lang/String;

    .line 120
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    .line 123
    move-result p1

    .line 124
    :cond_7b
    invoke-static {}, Lvo;->b()Lb4;

    .line 127
    move-result-object p1

    .line 128
    iget-boolean p1, p1, Lb4;->l:Z

    .line 130
    if-eqz p1, :cond_8d

    .line 132
    invoke-static {}, Lvo;->b()Lb4;

    .line 135
    move-result-object p1

    .line 136
    iget-object p1, p1, Lb4;->m:Ljava/lang/String;

    .line 138
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    .line 141
    move-result p1

    .line 142
    :cond_8d
    iget-object p1, p0, Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;->U:Ljava/lang/String;

    .line 144
    invoke-virtual {p1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 147
    iget-boolean p1, p0, Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;->X:Z

    .line 149
    const/4 v0, 0x1

    .line 150
    if-eqz p1, :cond_98

    .line 152
    goto :goto_a7

    .line 153
    :cond_98
    new-instance p1, Landroid/content/IntentFilter;

    .line 155
    const-string v1, "com.pig.pigvpn.action.activity"

    .line 157
    invoke-direct {p1, v1}, Landroid/content/IntentFilter;-><init>(Ljava/lang/String;)V

    .line 160
    const/4 v1, 0x4

    .line 161
    iget-object v3, p0, Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;->Y:Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity$vpnStopReceiver$1;

    .line 163
    invoke-static {p0, v3, p1, v1}, Lbe;->k(Landroid/content/Context;Landroid/content/BroadcastReceiver;Landroid/content/IntentFilter;I)V

    .line 166
    iput-boolean v0, p0, Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;->X:Z

    .line 168
    :goto_a7
    sget-object p1, Lce;->a:Lky0;

    .line 170
    sget-object p1, Lcom/jimbovpn/jimbo2023/data/local/sharepref/AppPreferences$Key;->CONNECTION_STATUS:Lcom/jimbovpn/jimbo2023/data/local/sharepref/AppPreferences$Key;

    .line 172
    invoke-virtual {p1}, Lcom/jimbovpn/jimbo2023/data/local/sharepref/AppPreferences$Key;->getBoolean()Z

    .line 175
    move-result p1

    .line 176
    if-eqz p1, :cond_b7

    .line 178
    const-string p1, "already_disconnected"

    .line 180
    invoke-virtual {p0, p1}, Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;->B(Ljava/lang/String;)V

    .line 183
    goto :goto_c1

    .line 184
    :cond_b7
    new-instance p1, Landroid/content/Intent;

    .line 186
    const-string v1, "pigvpnStopV2rayServiceAndDisconnectIntentFilter"

    .line 188
    invoke-direct {p1, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V

    .line 191
    invoke-virtual {p0, p1}, Landroid/content/Context;->sendBroadcast(Landroid/content/Intent;)V

    .line 194
    :goto_c1
    iget-object p1, p0, Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;->V:Lf3;

    .line 196
    invoke-virtual {p1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 199
    iget-object p1, p1, Lf3;->r:Ljava/lang/Object;

    .line 201
    check-cast p1, Lcom/jimbovpn/jimbo2023/app/ui/cv/ButtonRegular;

    .line 203
    new-instance v1, Lnd0;

    .line 205
    invoke-direct {v1, p0, v2}, Lnd0;-><init>(Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;I)V

    .line 208
    invoke-virtual {p1, v1}, Landroid/view/View;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 211
    iget-object p1, p0, Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;->V:Lf3;

    .line 213
    invoke-virtual {p1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 216
    iget-object p1, p1, Lf3;->g:Ljava/lang/Object;

    .line 218
    check-cast p1, Landroid/widget/ImageButton;

    .line 220
    new-instance v1, Lnd0;

    .line 222
    invoke-direct {v1, p0, v0}, Lnd0;-><init>(Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;I)V

    .line 225
    invoke-virtual {p1, v1}, Landroid/view/View;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 228
    sget-object p1, Lcom/jimbovpn/jimbo2023/data/local/sharepref/AppPreferences$Key;->DIS_CONNECT_DELAY:Lcom/jimbovpn/jimbo2023/data/local/sharepref/AppPreferences$Key;

    .line 230
    invoke-virtual {p1}, Lcom/jimbovpn/jimbo2023/data/local/sharepref/AppPreferences$Key;->getInt()I

    .line 233
    move-result v0

    .line 234
    if-lez v0, :cond_105

    .line 236
    new-instance v0, Landroid/os/Handler;

    .line 238
    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;

    .line 241
    move-result-object v1

    .line 242
    invoke-direct {v0, v1}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V

    .line 245
    new-instance v1, Lb3;

    .line 247
    const/16 v2, 0xc

    .line 249
    invoke-direct {v1, p0, v2}, Lb3;-><init>(Ljava/lang/Object;I)V

    .line 252
    invoke-virtual {p1}, Lcom/jimbovpn/jimbo2023/data/local/sharepref/AppPreferences$Key;->getInt()I

    .line 255
    move-result p0

    .line 256
    mul-int/lit16 p0, p0, 0x3e8

    .line 258
    int-to-long p0, p0

    .line 259
    invoke-virtual {v0, v1, p0, p1}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    .line 262
    :cond_105
    return-void

    .line 263
    :cond_106
    invoke-virtual {p1}, Landroid/view/View;->getResources()Landroid/content/res/Resources;

    .line 266
    move-result-object p0

    .line 267
    invoke-virtual {p0, v0}, Landroid/content/res/Resources;->getResourceName(I)Ljava/lang/String;

    .line 270
    move-result-object p0

    .line 271
    const-string p1, "Missing required view with ID: "

    .line 273
    invoke-virtual {p1, p0}, Ljava/lang/String;->concat(Ljava/lang/String;)Ljava/lang/String;

    .line 276
    move-result-object p0

    .line 277
    invoke-static {p0}, Luy0;->m(Ljava/lang/String;)V

    .line 280
    return-void
.end method

.method public final onDestroy()V
    .registers 2

    .line 1
    iget-boolean v0, p0, Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;->X:Z

    .line 3
    if-nez v0, :cond_5

    .line 5
    goto :goto_d

    .line 6
    :cond_5
    :try_start_5
    iget-object v0, p0, Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;->Y:Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity$vpnStopReceiver$1;

    .line 8
    invoke-virtual {p0, v0}, Landroid/content/Context;->unregisterReceiver(Landroid/content/BroadcastReceiver;)V
    :try_end_a
    .catchall {:try_start_5 .. :try_end_a} :catchall_a

    .line 11
    :catchall_a
    const/4 v0, 0x0

    .line 12
    iput-boolean v0, p0, Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;->X:Z

    .line 14
    :goto_d
    const/4 v0, 0x0

    .line 15
    iput-object v0, p0, Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;->V:Lf3;

    .line 17
    iput-object v0, p0, Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;->Z:Lcom/google/android/gms/ads/interstitial/InterstitialAd;

    .line 19
    iput-object v0, p0, Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;->a0:Lcom/google/android/gms/ads/rewardedinterstitial/RewardedInterstitialAd;

    .line 21
    invoke-super {p0}, Lb01;->onDestroy()V

    .line 24
    return-void
.end method

.method public final onUserEarnedReward(Lcom/google/android/gms/ads/rewarded/RewardItem;)V
    .registers 2

    invoke-virtual {p1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    return-void
.end method
