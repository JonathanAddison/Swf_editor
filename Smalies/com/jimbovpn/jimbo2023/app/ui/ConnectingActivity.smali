# classes3.dex

.class public final Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;
.super Lb01;
.source "SourceFile"


# static fields
.field public static final synthetic b0:I


# instance fields
.field public final U:Ljava/lang/String;

.field public V:Lnx;

.field public W:Z

.field public X:Z

.field public Y:Z

.field public final Z:Lbz;

.field public a0:Lcom/google/android/gms/ads/interstitial/InterstitialAd;


# direct methods
.method public constructor <init>()V
    .registers 3

    .line 1
    const/4 v0, 0x1

    .line 2
    invoke-direct {p0, v0}, Lb01;-><init>(I)V

    .line 5
    const-string v0, "ConnectingActivity"

    .line 7
    iput-object v0, p0, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->U:Ljava/lang/String;

    .line 9
    new-instance v0, Lbz;

    .line 11
    const/4 v1, 0x0

    .line 12
    invoke-direct {v0, p0, v1}, Lbz;-><init>(Lol;I)V

    .line 15
    iput-object v0, p0, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->Z:Lbz;

    .line 17
    return-void
.end method


# virtual methods
.method public final A()V
    .registers 3

    .line 1
    iget-boolean v0, p0, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->W:Z

    .line 3
    if-nez v0, :cond_1f

    .line 5
    iget-boolean v0, p0, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->X:Z

    .line 7
    if-nez v0, :cond_1f

    .line 9
    invoke-virtual {p0}, Landroid/app/Activity;->isFinishing()Z

    .line 12
    move-result v0

    .line 13
    if-eqz v0, :cond_f

    .line 15
    goto :goto_1f

    .line 16
    :cond_f
    const/4 v0, 0x1

    .line 17
    iput-boolean v0, p0, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->X:Z

    .line 19
    new-instance v0, Landroid/content/Intent;

    .line 21
    const-string v1, "pigvpnStopV2rayServiceAndDisconnectIntentFilter"

    .line 23
    invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V

    .line 26
    invoke-virtual {p0, v0}, Landroid/content/Context;->sendBroadcast(Landroid/content/Intent;)V

    .line 29
    invoke-virtual {p0}, Landroid/app/Activity;->finish()V

    .line 32
    :cond_1f
    :goto_1f
    return-void
.end method

.method public final B()V
    .registers 6

    .line 1
    const/4 v0, 0x1

    .line 2
    iput-boolean v0, p0, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->Y:Z

    .line 4
    :try_start_3
    const-string v1, "connectivity"

    .line 6
    invoke-virtual {p0, v1}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    .line 9
    move-result-object v1

    .line 10
    instance-of v2, v1, Landroid/net/ConnectivityManager;

    .line 12
    if-eqz v2, :cond_10

    .line 14
    check-cast v1, Landroid/net/ConnectivityManager;

    .line 16
    goto :goto_11

    .line 17
    :cond_10
    const/4 v1, 0x0

    .line 18
    :goto_11
    if-nez v1, :cond_15

    .line 20
    goto/16 :goto_f1

    .line 22
    :cond_15
    invoke-virtual {v1}, Landroid/net/ConnectivityManager;->getActiveNetwork()Landroid/net/Network;

    .line 25
    move-result-object v2

    .line 26
    if-nez v2, :cond_1d

    .line 28
    goto/16 :goto_f1

    .line 30
    :cond_1d
    invoke-virtual {v1, v2}, Landroid/net/ConnectivityManager;->getNetworkCapabilities(Landroid/net/Network;)Landroid/net/NetworkCapabilities;

    .line 33
    move-result-object v1

    .line 34
    if-nez v1, :cond_25

    .line 36
    goto/16 :goto_f1

    .line 38
    :cond_25
    const/4 v2, 0x0

    .line 39
    invoke-virtual {v1, v2}, Landroid/net/NetworkCapabilities;->hasTransport(I)Z

    .line 42
    move-result v3

    .line 43
    if-nez v3, :cond_39

    .line 45
    invoke-virtual {v1, v0}, Landroid/net/NetworkCapabilities;->hasTransport(I)Z

    .line 48
    move-result v3

    .line 49
    if-nez v3, :cond_39

    .line 51
    const/4 v3, 0x4

    .line 52
    invoke-virtual {v1, v3}, Landroid/net/NetworkCapabilities;->hasTransport(I)Z

    .line 55
    move-result v1
    :try_end_37
    .catch Ljava/lang/Exception; {:try_start_3 .. :try_end_37} :catch_f1

    .line 56
    if-eqz v1, :cond_f1

    .line 58
    :cond_39
    iget-object v1, p0, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->V:Lnx;

    .line 60
    invoke-virtual {v1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 63
    iget-object v1, v1, Lnx;->v:Ljava/lang/Object;

    .line 65
    check-cast v1, Lcom/jimbovpn/jimbo2023/app/ui/cv/TextViewExtraBold;

    .line 67
    invoke-virtual {p0}, Lr8;->getResources()Landroid/content/res/Resources;

    .line 70
    move-result-object v3

    .line 71
    const v4, 0x7f1301fb

    .line 74
    invoke-virtual {v3, v4}, Landroid/content/res/Resources;->getString(I)Ljava/lang/String;

    .line 77
    move-result-object v3

    .line 78
    invoke-virtual {v1, v3}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 81
    iget-object v1, p0, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->V:Lnx;

    .line 83
    invoke-virtual {v1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 86
    iget-object v1, v1, Lnx;->u:Ljava/lang/Object;

    .line 88
    check-cast v1, Landroid/widget/ProgressBar;

    .line 90
    const/16 v3, 0x8

    .line 92
    invoke-virtual {v1, v3}, Landroid/view/View;->setVisibility(I)V

    .line 95
    sget-object v1, Lce;->a:Lky0;

    .line 97
    sget-object v1, Lcom/jimbovpn/jimbo2023/data/local/sharepref/AppPreferences$Key;->CLICK_TO_CON:Lcom/jimbovpn/jimbo2023/data/local/sharepref/AppPreferences$Key;

    .line 99
    invoke-virtual {v1}, Lcom/jimbovpn/jimbo2023/data/local/sharepref/AppPreferences$Key;->getBoolean()Z

    .line 102
    move-result v1

    .line 103
    if-nez v1, :cond_85

    .line 105
    iput-boolean v0, p0, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->W:Z

    .line 107
    iget-object v0, p0, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->V:Lnx;

    .line 109
    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 112
    iget-object v0, v0, Lnx;->r:Ljava/lang/Object;

    .line 114
    check-cast v0, Lcom/jimbovpn/jimbo2023/app/ui/cv/ButtonRegular;

    .line 116
    invoke-virtual {v0, v3}, Landroid/view/View;->setVisibility(I)V

    .line 119
    iget-object v0, p0, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->a0:Lcom/google/android/gms/ads/interstitial/InterstitialAd;

    .line 121
    if-eqz v0, :cond_7e

    .line 123
    invoke-virtual {p0}, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->D()V

    .line 126
    goto :goto_e5

    .line 127
    :cond_7e
    invoke-virtual {p0}, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->C()V

    .line 130
    invoke-virtual {p0}, Landroid/app/Activity;->finish()V

    .line 133
    goto :goto_e5

    .line 134
    :cond_85
    sget-object v0, Lcom/jimbovpn/jimbo2023/data/local/sharepref/AppPreferences$Key;->IS_IRANIAN_USER:Lcom/jimbovpn/jimbo2023/data/local/sharepref/AppPreferences$Key;

    .line 136
    invoke-virtual {v0}, Lcom/jimbovpn/jimbo2023/data/local/sharepref/AppPreferences$Key;->getBoolean()Z

    .line 139
    move-result v0

    .line 140
    if-nez v0, :cond_b4

    .line 142
    invoke-static {}, Lvo;->b()Lb4;

    .line 145
    move-result-object v0

    .line 146
    iget-boolean v0, v0, Lb4;->f:Z

    .line 148
    if-eqz v0, :cond_b4

    .line 150
    invoke-static {}, Lvo;->b()Lb4;

    .line 153
    move-result-object v0

    .line 154
    iget-object v0, v0, Lb4;->g:Ljava/lang/String;

    .line 156
    invoke-virtual {v0}, Ljava/lang/String;->length()I

    .line 159
    move-result v0

    .line 160
    if-lez v0, :cond_b4

    .line 162
    iget-object v0, p0, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->a0:Lcom/google/android/gms/ads/interstitial/InterstitialAd;

    .line 164
    if-eqz v0, :cond_b4

    .line 166
    iget-object v0, p0, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->V:Lnx;

    .line 168
    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 171
    iget-object v0, v0, Lnx;->v:Ljava/lang/Object;

    .line 173
    check-cast v0, Lcom/jimbovpn/jimbo2023/app/ui/cv/TextViewExtraBold;

    .line 175
    const v1, 0x7f130068

    .line 178
    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setText(I)V

    .line 181
    :cond_b4
    iget-object v0, p0, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->V:Lnx;

    .line 183
    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 186
    iget-object v0, v0, Lnx;->r:Ljava/lang/Object;

    .line 188
    check-cast v0, Lcom/jimbovpn/jimbo2023/app/ui/cv/ButtonRegular;

    .line 190
    const/high16 v1, 0x7f090000

    .line 192
    invoke-static {p0, v1}, Ly72;->a(Landroid/content/Context;I)Landroid/graphics/Typeface;

    .line 195
    move-result-object v1

    .line 196
    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setTypeface(Landroid/graphics/Typeface;)V

    .line 199
    iget-object v0, p0, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->V:Lnx;

    .line 201
    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 204
    iget-object v0, v0, Lnx;->r:Ljava/lang/Object;

    .line 206
    check-cast v0, Lcom/jimbovpn/jimbo2023/app/ui/cv/ButtonRegular;

    .line 208
    const v1, 0x7f06003e

    .line 211
    invoke-virtual {p0, v1}, Landroid/content/Context;->getColor(I)I

    .line 214
    move-result v1

    .line 215
    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setTextColor(I)V

    .line 218
    iget-object v0, p0, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->V:Lnx;

    .line 220
    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 223
    iget-object v0, v0, Lnx;->r:Ljava/lang/Object;

    .line 225
    check-cast v0, Lcom/jimbovpn/jimbo2023/app/ui/cv/ButtonRegular;

    .line 227
    invoke-virtual {v0, v2}, Landroid/view/View;->setVisibility(I)V

    .line 230
    :goto_e5
    iget-object p0, p0, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->V:Lnx;

    .line 232
    invoke-virtual {p0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 235
    iget-object p0, p0, Lnx;->g:Ljava/lang/Object;

    .line 237
    check-cast p0, Landroid/widget/ImageButton;

    .line 239
    invoke-virtual {p0, v2}, Landroid/view/View;->setVisibility(I)V

    .line 242
    :catch_f1
    :cond_f1
    :goto_f1
    return-void
.end method

.method public final C()V
    .registers 6

    .line 1
    new-instance v0, Landroid/content/Intent;

    .line 3
    const-string v1, "pigvpnconnectV2rayBroadCastIntentFilter"

    .line 5
    invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V

    .line 8
    invoke-virtual {p0}, Landroid/content/Context;->getPackageName()Ljava/lang/String;

    .line 11
    move-result-object v1

    .line 12
    invoke-virtual {v0, v1}, Landroid/content/Intent;->setPackage(Ljava/lang/String;)Landroid/content/Intent;

    .line 15
    move-result-object v0

    .line 16
    invoke-virtual {p0}, Landroid/app/Activity;->getIntent()Landroid/content/Intent;

    .line 19
    move-result-object v1

    .line 20
    const-string v2, "auto_connect_session_id"

    .line 22
    invoke-virtual {v1, v2}, Landroid/content/Intent;->getStringExtra(Ljava/lang/String;)Ljava/lang/String;

    .line 25
    move-result-object v1

    .line 26
    invoke-virtual {v0, v2, v1}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;

    .line 29
    move-result-object v0

    .line 30
    invoke-virtual {p0}, Landroid/app/Activity;->getIntent()Landroid/content/Intent;

    .line 33
    move-result-object v1

    .line 34
    const-wide/16 v2, -0x1

    .line 36
    const-string v4, "auto_connect_attempt_id"

    .line 38
    invoke-virtual {v1, v4, v2, v3}, Landroid/content/Intent;->getLongExtra(Ljava/lang/String;J)J

    .line 41
    move-result-wide v1

    .line 42
    invoke-virtual {v0, v4, v1, v2}, Landroid/content/Intent;->putExtra(Ljava/lang/String;J)Landroid/content/Intent;

    .line 45
    move-result-object v0

    .line 46
    invoke-virtual {p0, v0}, Landroid/content/Context;->sendBroadcast(Landroid/content/Intent;)V

    .line 49
    return-void
.end method

.method public final D()V
    .registers 4

    .line 1
    sget-object v0, Llw0;->ADMOB:Llw0;

    .line 3
    iget-object v0, p0, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->U:Ljava/lang/String;

    .line 5
    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 8
    iget-object v0, p0, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->a0:Lcom/google/android/gms/ads/interstitial/InterstitialAd;

    .line 10
    if-eqz v0, :cond_27

    .line 12
    const-string v0, "IntC"

    .line 14
    const-string v1, "ConnectingActivity.showInterstitialConnect"

    .line 16
    const/4 v2, 0x0

    .line 17
    invoke-static {p0, v0, v1, v2}, Lsp;->e(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Boolean;)Z

    .line 20
    move-result v0

    .line 21
    if-nez v0, :cond_20

    .line 23
    const/4 v0, 0x1

    .line 24
    iput-boolean v0, p0, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->W:Z

    .line 26
    invoke-virtual {p0}, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->C()V

    .line 29
    invoke-virtual {p0}, Landroid/app/Activity;->finish()V

    .line 32
    return-void

    .line 33
    :cond_20
    iget-object v0, p0, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->a0:Lcom/google/android/gms/ads/interstitial/InterstitialAd;

    .line 35
    if-eqz v0, :cond_27

    .line 37
    invoke-virtual {v0, p0}, Lcom/google/android/gms/ads/interstitial/InterstitialAd;->show(Landroid/app/Activity;)V

    .line 40
    :cond_27
    return-void
.end method

.method public final onCreate(Landroid/os/Bundle;)V
    .registers 10

    .line 1
    const-string v0, "-"

    .line 3
    const-string v1, ""

    .line 5
    invoke-super {p0, p1}, Lb01;->onCreate(Landroid/os/Bundle;)V

    .line 8
    sget-object p1, Lmz1;->x:Lmz1;

    .line 10
    iget-object p1, p1, Lmz1;->u:Ldc1;

    .line 12
    iget-object v2, p0, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->Z:Lbz;

    .line 14
    invoke-virtual {p1, v2}, Ldc1;->f(Lzb1;)V

    .line 17
    sget-object p1, Llw0;->ADMOB:Llw0;

    .line 19
    sget-object p1, Lce;->a:Lky0;

    .line 21
    invoke-static {}, Lce;->f()Z

    .line 24
    iget-object p1, p0, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->U:Ljava/lang/String;

    .line 26
    invoke-virtual {p1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 29
    invoke-static {p0}, Lx7;->a(Lol;)V

    .line 32
    const/4 v2, 0x1

    .line 33
    const/4 v3, 0x4

    .line 34
    :try_start_21
    invoke-virtual {p0}, Landroid/app/Activity;->getLayoutInflater()Landroid/view/LayoutInflater;

    .line 37
    move-result-object v4

    .line 38
    invoke-static {v4}, Lnx;->i(Landroid/view/LayoutInflater;)Lnx;

    .line 41
    move-result-object v4

    .line 42
    iput-object v4, p0, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->V:Lnx;

    .line 44
    invoke-virtual {p0}, Landroid/app/Activity;->getWindow()Landroid/view/Window;

    .line 47
    move-result-object v4

    .line 48
    const/16 v5, 0x80

    .line 50
    invoke-virtual {v4, v5}, Landroid/view/Window;->addFlags(I)V

    .line 53
    iget-object v4, p0, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->V:Lnx;

    .line 55
    invoke-virtual {v4}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 58
    iget-object v4, v4, Lnx;->a:Ljava/lang/Object;

    .line 60
    check-cast v4, Landroidx/appcompat/widget/LinearLayoutCompat;

    .line 62
    invoke-virtual {p0, v4}, Lr8;->setContentView(Landroid/view/View;)V

    .line 65
    iget-object v4, p0, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->V:Lnx;

    .line 67
    invoke-virtual {v4}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 70
    iget-object v4, v4, Lnx;->g:Ljava/lang/Object;

    .line 72
    check-cast v4, Landroid/widget/ImageButton;

    .line 74
    invoke-virtual {v4, v3}, Landroid/view/View;->setVisibility(I)V

    .line 77
    iget-object v4, p0, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->V:Lnx;

    .line 79
    invoke-virtual {v4}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 82
    iget-object v4, v4, Lnx;->r:Ljava/lang/Object;

    .line 84
    check-cast v4, Lcom/jimbovpn/jimbo2023/app/ui/cv/ButtonRegular;

    .line 86
    invoke-virtual {v4, v3}, Landroid/view/View;->setVisibility(I)V

    .line 89
    invoke-static {v2}, Lce;->o(Z)V

    .line 92
    iget-object v4, p0, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->V:Lnx;

    .line 94
    invoke-virtual {v4}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 97
    iget-object v4, v4, Lnx;->v:Ljava/lang/Object;

    .line 99
    check-cast v4, Lcom/jimbovpn/jimbo2023/app/ui/cv/TextViewExtraBold;

    .line 101
    invoke-virtual {p0}, Lr8;->getResources()Landroid/content/res/Resources;

    .line 104
    move-result-object v5

    .line 105
    const v6, 0x7f1301f8

    .line 108
    invoke-virtual {v5, v6}, Landroid/content/res/Resources;->getString(I)Ljava/lang/String;

    .line 111
    move-result-object v5

    .line 112
    invoke-virtual {v4, v5}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V
    :try_end_72
    .catch Ljava/lang/Exception; {:try_start_21 .. :try_end_72} :catch_73

    .line 115
    goto :goto_79

    .line 116
    :catch_73
    move-exception v4

    .line 117
    const-string v5, "onCreate"

    .line 119
    invoke-static {p1, v5, v0, v4, v1}, Loz0;->y(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Exception;Ljava/lang/String;)V

    .line 122
    :goto_79
    iget-object v4, p0, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->V:Lnx;

    .line 124
    invoke-virtual {v4}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 127
    iget-object v4, v4, Lnx;->r:Ljava/lang/Object;

    .line 129
    check-cast v4, Lcom/jimbovpn/jimbo2023/app/ui/cv/ButtonRegular;

    .line 131
    new-instance v5, Lyy;

    .line 133
    const/4 v6, 0x0

    .line 134
    invoke-direct {v5, p0, v6}, Lyy;-><init>(Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;I)V

    .line 137
    invoke-virtual {v4, v5}, Landroid/view/View;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 140
    iget-object v4, p0, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->V:Lnx;

    .line 142
    invoke-virtual {v4}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 145
    iget-object v4, v4, Lnx;->t:Ljava/lang/Object;

    .line 147
    check-cast v4, Lcom/jimbovpn/jimbo2023/app/ui/cv/ButtonRegular;

    .line 149
    new-instance v5, Lyy;

    .line 151
    invoke-direct {v5, p0, v2}, Lyy;-><init>(Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;I)V

    .line 154
    invoke-virtual {v4, v5}, Landroid/view/View;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 157
    iget-object v4, p0, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->V:Lnx;

    .line 159
    invoke-virtual {v4}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 162
    iget-object v4, v4, Lnx;->g:Ljava/lang/Object;

    .line 164
    check-cast v4, Landroid/widget/ImageButton;

    .line 166
    new-instance v5, Lyy;

    .line 168
    const/4 v7, 0x2

    .line 169
    invoke-direct {v5, p0, v7}, Lyy;-><init>(Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;I)V

    .line 172
    invoke-virtual {v4, v5}, Landroid/view/View;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 175
    iget-object v4, p0, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->V:Lnx;

    .line 177
    invoke-virtual {v4}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 180
    iget-object v4, v4, Lnx;->d:Ljava/lang/Object;

    .line 182
    check-cast v4, Landroid/widget/FrameLayout;

    .line 184
    const/16 v5, 0x8

    .line 186
    invoke-virtual {v4, v5}, Landroid/view/View;->setVisibility(I)V

    .line 189
    const/4 v4, 0x0

    .line 190
    :try_start_bd
    const-string v5, "connectivity"

    .line 192
    invoke-virtual {p0, v5}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    .line 195
    move-result-object v5

    .line 196
    instance-of v7, v5, Landroid/net/ConnectivityManager;

    .line 198
    if-eqz v7, :cond_ca

    .line 200
    check-cast v5, Landroid/net/ConnectivityManager;

    .line 202
    goto :goto_cb

    .line 203
    :cond_ca
    move-object v5, v4

    .line 204
    :goto_cb
    if-nez v5, :cond_ce

    .line 206
    goto :goto_133

    .line 207
    :cond_ce
    invoke-virtual {v5}, Landroid/net/ConnectivityManager;->getActiveNetwork()Landroid/net/Network;

    .line 210
    move-result-object v7

    .line 211
    if-nez v7, :cond_d5

    .line 213
    goto :goto_133

    .line 214
    :cond_d5
    invoke-virtual {v5, v7}, Landroid/net/ConnectivityManager;->getNetworkCapabilities(Landroid/net/Network;)Landroid/net/NetworkCapabilities;

    .line 217
    move-result-object v5

    .line 218
    if-nez v5, :cond_dc

    .line 220
    goto :goto_133

    .line 221
    :cond_dc
    invoke-virtual {v5, v6}, Landroid/net/NetworkCapabilities;->hasTransport(I)Z

    .line 224
    move-result v7

    .line 225
    if-nez v7, :cond_ee

    .line 227
    invoke-virtual {v5, v2}, Landroid/net/NetworkCapabilities;->hasTransport(I)Z

    .line 230
    move-result v2

    .line 231
    if-nez v2, :cond_ee

    .line 233
    invoke-virtual {v5, v3}, Landroid/net/NetworkCapabilities;->hasTransport(I)Z

    .line 236
    move-result v2
    :try_end_ec
    .catch Ljava/lang/Exception; {:try_start_bd .. :try_end_ec} :catch_133

    .line 237
    if-eqz v2, :cond_133

    .line 239
    :cond_ee
    invoke-static {}, Lvo;->b()Lb4;

    .line 242
    move-result-object v2

    .line 243
    iget-boolean v2, v2, Lb4;->f:Z

    .line 245
    if-eqz v2, :cond_130

    .line 247
    invoke-static {}, Lvo;->b()Lb4;

    .line 250
    move-result-object v2

    .line 251
    iget-object v2, v2, Lb4;->g:Ljava/lang/String;

    .line 253
    invoke-virtual {v2}, Ljava/lang/String;->length()I

    .line 256
    move-result v2

    .line 257
    if-lez v2, :cond_130

    .line 259
    invoke-static {p0}, Ljv;->F(Landroid/content/Context;)Z

    .line 262
    move-result v2

    .line 263
    if-eqz v2, :cond_10c

    .line 265
    invoke-virtual {p0}, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->B()V

    .line 268
    goto :goto_133

    .line 269
    :cond_10c
    :try_start_10c
    invoke-static {}, Lvo;->b()Lb4;

    .line 272
    move-result-object v2

    .line 273
    iget-object v2, v2, Lb4;->g:Ljava/lang/String;

    .line 275
    new-instance v3, Lcom/google/android/gms/ads/admanager/AdManagerAdRequest$Builder;

    .line 277
    invoke-direct {v3}, Lcom/google/android/gms/ads/admanager/AdManagerAdRequest$Builder;-><init>()V

    .line 280
    invoke-virtual {v3}, Lcom/google/android/gms/ads/admanager/AdManagerAdRequest$Builder;->build()Lcom/google/android/gms/ads/admanager/AdManagerAdRequest;

    .line 283
    move-result-object v3

    .line 284
    invoke-virtual {v3}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 287
    sget-object v5, Llw0;->ADMOB:Llw0;

    .line 289
    new-instance v5, Ldz;

    .line 291
    invoke-direct {v5, p0, v6}, Ldz;-><init>(Lol;I)V

    .line 294
    invoke-virtual {p0}, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->B()V
    :try_end_128
    .catch Ljava/lang/Exception; {:try_start_10c .. :try_end_128} :catch_129

    .line 297
    goto :goto_133

    .line 298
    :catch_129
    move-exception v2

    .line 299
    const-string v3, "loadInterstitialConnectWithoutVPN"

    .line 301
    invoke-static {p1, v3, v0, v2, v1}, Loz0;->y(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Exception;Ljava/lang/String;)V

    .line 304
    goto :goto_133

    .line 305
    :cond_130
    invoke-virtual {p0}, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->B()V

    .line 308
    :catch_133
    :cond_133
    :goto_133
    sget-object p1, Lce;->a:Lky0;

    .line 310
    sget-object p1, Lcom/jimbovpn/jimbo2023/data/local/sharepref/AppPreferences$Key;->CONNECT_DELAY:Lcom/jimbovpn/jimbo2023/data/local/sharepref/AppPreferences$Key;

    .line 312
    invoke-virtual {p1}, Lcom/jimbovpn/jimbo2023/data/local/sharepref/AppPreferences$Key;->getInt()I

    .line 315
    move-result p1

    .line 316
    if-lez p1, :cond_14a

    .line 318
    invoke-static {p0}, Loc4;->i(Lac1;)Lub1;

    .line 321
    move-result-object p1

    .line 322
    new-instance v0, Lm8;

    .line 324
    const/4 v1, 0x3

    .line 325
    invoke-direct {v0, p0, v4, v1}, Lm8;-><init>(Ljava/lang/Object;Lp20;I)V

    .line 328
    invoke-static {p1, v4, v4, v0, v1}, Lo03;->w(Lr30;Lh30;Lv30;Lkv0;I)Lrq2;

    .line 331
    :cond_14a
    invoke-virtual {p0}, Ldx;->k()Los1;

    .line 334
    move-result-object p1

    .line 335
    new-instance v0, Lfz;

    .line 337
    invoke-direct {v0, p0, v6}, Lfz;-><init>(Lol;I)V

    .line 340
    invoke-virtual {p1, v0, p0}, Los1;->a(Lfz;Lac1;)V

    .line 343
    return-void
.end method

.method public final onDestroy()V
    .registers 3

    .line 1
    sget-object v0, Lmz1;->x:Lmz1;

    .line 3
    sget-object v0, Lmz1;->x:Lmz1;

    .line 5
    iget-object v0, v0, Lmz1;->u:Ldc1;

    .line 7
    iget-object v1, p0, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->Z:Lbz;

    .line 9
    invoke-virtual {v0, v1}, Ldc1;->r(Lzb1;)V

    .line 12
    sget-object v0, Llw0;->ADMOB:Llw0;

    .line 14
    iget-object v0, p0, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->U:Ljava/lang/String;

    .line 16
    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 19
    const/4 v0, 0x0

    .line 20
    iput-object v0, p0, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->V:Lnx;

    .line 22
    iput-object v0, p0, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->a0:Lcom/google/android/gms/ads/interstitial/InterstitialAd;

    .line 24
    invoke-super {p0}, Lb01;->onDestroy()V

    .line 27
    return-void
.end method

.method public final onResume()V
    .registers 1

    .line 1
    invoke-super {p0}, Lol;->onResume()V

    .line 4
    sget-object p0, Lce;->a:Lky0;

    .line 6
    const/4 p0, 0x1

    .line 7
    invoke-static {p0}, Lce;->o(Z)V

    .line 10
    return-void
.end method

.method public final onUserLeaveHint()V
    .registers 1

    .line 1
    invoke-super {p0}, Ldx;->onUserLeaveHint()V

    .line 4
    invoke-virtual {p0}, Lcom/jimbovpn/jimbo2023/app/ui/ConnectingActivity;->A()V

    .line 7
    return-void
.end method
