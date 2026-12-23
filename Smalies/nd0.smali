# classes3.dex

.class public final synthetic Lnd0;
.super Ljava/lang/Object;
.source "SourceFile"

# interfaces
.implements Landroid/view/View$OnClickListener;


# instance fields
.field public final synthetic a:I

.field public final synthetic d:Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;


# direct methods
.method public synthetic constructor <init>(Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;I)V
    .registers 3

    .line 1
    iput p2, p0, Lnd0;->a:I

    iput-object p1, p0, Lnd0;->d:Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public final onClick(Landroid/view/View;)V
    .registers 7

    .line 1
    iget p1, p0, Lnd0;->a:I

    .line 3
    iget-object p0, p0, Lnd0;->d:Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;

    .line 5
    packed-switch p1, :pswitch_data_11e

    .line 8
    sget p1, Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;->b0:I

    .line 10
    :try_start_9
    new-instance p1, Landroid/app/Dialog;

    .line 12
    invoke-direct {p1, p0}, Landroid/app/Dialog;-><init>(Landroid/content/Context;)V

    .line 15
    invoke-virtual {p1}, Landroid/app/Dialog;->getLayoutInflater()Landroid/view/LayoutInflater;

    .line 18
    move-result-object v0

    .line 19
    invoke-static {v0}, Lf3;->d(Landroid/view/LayoutInflater;)Lf3;

    .line 22
    move-result-object v0

    .line 23
    iget-object v1, v0, Lf3;->d:Ljava/lang/Object;

    .line 25
    check-cast v1, Lcom/jimbovpn/jimbo2023/app/ui/cv/TextViewRegular;

    .line 27
    const v2, 0x7f1300a9

    .line 30
    invoke-virtual {p0, v2}, Landroid/content/Context;->getString(I)Ljava/lang/String;

    .line 33
    move-result-object v2

    .line 34
    invoke-virtual {v1, v2}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 37
    iget-object v1, v0, Lf3;->r:Ljava/lang/Object;

    .line 39
    check-cast v1, Lcom/jimbovpn/jimbo2023/app/ui/cv/ButtonRegular;

    .line 41
    new-instance v2, Lzy;

    .line 43
    const/4 v3, 0x1

    .line 44
    invoke-direct {v2, p1, v3}, Lzy;-><init>(Landroid/app/Dialog;I)V

    .line 47
    invoke-virtual {v1, v2}, Landroid/view/View;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 50
    iget-object v1, v0, Lf3;->t:Ljava/lang/Object;

    .line 52
    check-cast v1, Lcom/jimbovpn/jimbo2023/app/ui/cv/ButtonRegular;

    .line 54
    new-instance v2, Laz;

    .line 56
    invoke-direct {v2, p1, p0, v3}, Laz;-><init>(Landroid/app/Dialog;Ljava/lang/Object;I)V

    .line 59
    invoke-virtual {v1, v2}, Landroid/view/View;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 62
    iget-object v1, v0, Lf3;->g:Ljava/lang/Object;

    .line 64
    check-cast v1, Landroidx/appcompat/widget/LinearLayoutCompat;

    .line 66
    invoke-virtual {p1, v1}, Landroid/app/Dialog;->setContentView(Landroid/view/View;)V

    .line 69
    iget-object v0, v0, Lf3;->a:Ljava/lang/Object;

    .line 71
    check-cast v0, Landroidx/appcompat/widget/LinearLayoutCompat;

    .line 73
    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 76
    invoke-virtual {p1}, Landroid/app/Dialog;->getWindow()Landroid/view/Window;

    .line 79
    move-result-object v1

    .line 80
    if-eqz v1, :cond_57

    .line 82
    const v2, 0x3ecccccd  # 0.4f

    .line 85
    invoke-virtual {v1, v2}, Landroid/view/Window;->setDimAmount(F)V

    .line 88
    :cond_57
    invoke-virtual {p1}, Landroid/app/Dialog;->getWindow()Landroid/view/Window;

    .line 91
    move-result-object v1

    .line 92
    if-eqz v1, :cond_66

    .line 94
    new-instance v2, Landroid/graphics/drawable/ColorDrawable;

    .line 96
    const/4 v4, 0x0

    .line 97
    invoke-direct {v2, v4}, Landroid/graphics/drawable/ColorDrawable;-><init>(I)V

    .line 100
    invoke-virtual {v1, v2}, Landroid/view/Window;->setBackgroundDrawable(Landroid/graphics/drawable/Drawable;)V

    .line 103
    :cond_66
    invoke-virtual {p1}, Landroid/app/Dialog;->getContext()Landroid/content/Context;

    .line 106
    move-result-object v1

    .line 107
    invoke-virtual {v1}, Landroid/content/Context;->getResources()Landroid/content/res/Resources;

    .line 110
    move-result-object v1

    .line 111
    invoke-virtual {v1}, Landroid/content/res/Resources;->getDisplayMetrics()Landroid/util/DisplayMetrics;

    .line 114
    move-result-object v1

    .line 115
    iget v1, v1, Landroid/util/DisplayMetrics;->widthPixels:I

    .line 117
    int-to-float v1, v1

    .line 118
    const v2, 0x3f666666  # 0.9f

    .line 121
    mul-float/2addr v1, v2

    .line 122
    float-to-int v1, v1

    .line 123
    invoke-virtual {v0}, Landroid/view/View;->getLayoutParams()Landroid/view/ViewGroup$LayoutParams;

    .line 126
    move-result-object v2

    .line 127
    iput v1, v2, Landroid/view/ViewGroup$LayoutParams;->width:I

    .line 129
    invoke-virtual {v0, v2}, Landroid/view/View;->setLayoutParams(Landroid/view/ViewGroup$LayoutParams;)V

    .line 132
    invoke-virtual {p1, v3}, Landroid/app/Dialog;->setCancelable(Z)V

    .line 135
    invoke-virtual {p1}, Landroid/app/Dialog;->show()V
    :try_end_89
    .catch Ljava/lang/Exception; {:try_start_9 .. :try_end_89} :catch_8a

    .line 138
    goto :goto_94

    .line 139
    :catch_8a
    move-exception p1

    .line 140
    iget-object p0, p0, Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;->U:Ljava/lang/String;

    .line 142
    const-string v0, "showExitDialog"

    .line 144
    const-string v1, ""

    .line 146
    invoke-static {p0, v0, p1, v1}, Loz0;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Exception;Ljava/lang/String;)V

    .line 149
    :goto_94
    return-void

    .line 150
    :pswitch_95  #0x0
    sget p1, Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;->b0:I

    .line 152
    invoke-virtual {p0}, Landroid/app/Activity;->finish()V

    .line 155
    iget-object p1, p0, Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;->V:Lf3;

    .line 157
    invoke-virtual {p1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 160
    iget-object p1, p1, Lf3;->r:Ljava/lang/Object;

    .line 162
    check-cast p1, Lcom/jimbovpn/jimbo2023/app/ui/cv/ButtonRegular;

    .line 164
    const/4 v0, 0x4

    .line 165
    invoke-virtual {p1, v0}, Landroid/view/View;->setVisibility(I)V

    .line 168
    iget-object p1, p0, Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;->V:Lf3;

    .line 170
    invoke-virtual {p1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 173
    iget-object p1, p1, Lf3;->d:Ljava/lang/Object;

    .line 175
    check-cast p1, Landroid/widget/TextView;

    .line 177
    const v0, 0x7f1300a4

    .line 180
    invoke-virtual {p0, v0}, Landroid/content/Context;->getString(I)Ljava/lang/String;

    .line 183
    move-result-object v0

    .line 184
    invoke-virtual {p1, v0}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 187
    invoke-static {}, Lvo;->b()Lb4;

    .line 190
    move-result-object p1

    .line 191
    iget-boolean p1, p1, Lb4;->l:Z

    .line 193
    const/4 v0, 0x0

    .line 194
    if-eqz p1, :cond_e9

    .line 196
    invoke-static {}, Lvo;->b()Lb4;

    .line 199
    move-result-object p1

    .line 200
    iget-object p1, p1, Lb4;->m:Ljava/lang/String;

    .line 202
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    .line 205
    move-result p1

    .line 206
    if-lez p1, :cond_e9

    .line 208
    iget-object p1, p0, Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;->a0:Lcom/google/android/gms/ads/rewardedinterstitial/RewardedInterstitialAd;

    .line 210
    if-eqz p1, :cond_e9

    .line 212
    const-string p1, "RewIntDis"

    .line 214
    const-string v1, "DisConnectingActivity.showRewardInterstitialDisconnect"

    .line 216
    invoke-static {p0, p1, v1, v0}, Lsp;->e(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Boolean;)Z

    .line 219
    move-result p1

    .line 220
    if-nez p1, :cond_e1

    .line 222
    invoke-virtual {p0}, Landroid/app/Activity;->finish()V

    .line 225
    goto :goto_11c

    .line 226
    :cond_e1
    iget-object p1, p0, Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;->a0:Lcom/google/android/gms/ads/rewardedinterstitial/RewardedInterstitialAd;

    .line 228
    if-eqz p1, :cond_11c

    .line 230
    invoke-virtual {p1, p0, p0}, Lcom/google/android/gms/ads/rewardedinterstitial/RewardedInterstitialAd;->show(Landroid/app/Activity;Lcom/google/android/gms/ads/OnUserEarnedRewardListener;)V

    .line 233
    goto :goto_11c

    .line 234
    :cond_e9
    invoke-static {}, Lvo;->b()Lb4;

    .line 237
    move-result-object p1

    .line 238
    iget-boolean p1, p1, Lb4;->h:Z

    .line 240
    if-eqz p1, :cond_119

    .line 242
    invoke-static {}, Lvo;->b()Lb4;

    .line 245
    move-result-object p1

    .line 246
    iget-object p1, p1, Lb4;->i:Ljava/lang/String;

    .line 248
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    .line 251
    move-result p1

    .line 252
    if-lez p1, :cond_119

    .line 254
    iget-object p1, p0, Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;->Z:Lcom/google/android/gms/ads/interstitial/InterstitialAd;

    .line 256
    if-eqz p1, :cond_119

    .line 258
    sget-object p1, Llw0;->ADMOB:Llw0;

    .line 260
    const-string p1, "IntD"

    .line 262
    const-string v1, "DisConnectingActivity.showInterstitialDisconnect"

    .line 264
    invoke-static {p0, p1, v1, v0}, Lsp;->e(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Boolean;)Z

    .line 267
    move-result p1

    .line 268
    if-nez p1, :cond_111

    .line 270
    invoke-virtual {p0}, Landroid/app/Activity;->finish()V

    .line 273
    goto :goto_11c

    .line 274
    :cond_111
    iget-object p1, p0, Lcom/jimbovpn/jimbo2023/app/ui/DisConnectingActivity;->Z:Lcom/google/android/gms/ads/interstitial/InterstitialAd;

    .line 276
    if-eqz p1, :cond_11c

    .line 278
    invoke-virtual {p1, p0}, Lcom/google/android/gms/ads/interstitial/InterstitialAd;->show(Landroid/app/Activity;)V

    .line 281
    goto :goto_11c

    .line 282
    :cond_119
    invoke-virtual {p0}, Landroid/app/Activity;->finish()V

    .line 285
    :cond_11c
    :goto_11c
    return-void

    .line 286
    nop

    .line 287
    :pswitch_data_11e
    .packed-switch 0x0
        :pswitch_95  #00000000
    .end packed-switch
.end method
