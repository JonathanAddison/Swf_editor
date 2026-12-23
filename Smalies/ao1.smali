# classes3.dex

.class public final Lao1;
.super Ljava/lang/Object;
.source "SourceFile"

# interfaces
.implements Lvp1;
.implements Lcom/google/android/gms/tasks/OnCompleteListener;
.implements Lcom/google/android/gms/ads/mediation/customevent/CustomEventInterstitialListener;
.implements Lwa4;
.implements Ll62;
.implements Lm14;
.implements Lpu3;


# static fields
.field public static t:Lao1;

.field public static u:Lao1;


# instance fields
.field public final synthetic a:I

.field public d:Ljava/lang/Object;

.field public g:Ljava/lang/Object;

.field public r:Ljava/lang/Object;


# direct methods
.method public constructor <init>(I)V
    .registers 6

    .line 1
    iput p1, p0, Lao1;->a:I

    .line 3
    sparse-switch p1, :sswitch_data_74

    .line 6
    invoke-static {}, Ljava/util/UUID;->randomUUID()Ljava/util/UUID;

    .line 9
    move-result-object p1

    .line 10
    invoke-virtual {p1}, Ljava/util/UUID;->toString()Ljava/lang/String;

    .line 13
    move-result-object p1

    .line 14
    invoke-virtual {p1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 17
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 20
    sget-object v0, Lbq;->r:Lbq;

    .line 22
    invoke-static {p1}, Lsp;->m(Ljava/lang/String;)Lbq;

    .line 25
    move-result-object p1

    .line 26
    iput-object p1, p0, Lao1;->d:Ljava/lang/Object;

    .line 28
    sget-object p1, Lco1;->f:Lll1;

    .line 30
    iput-object p1, p0, Lao1;->g:Ljava/lang/Object;

    .line 32
    new-instance p1, Ljava/util/ArrayList;

    .line 34
    invoke-direct {p1}, Ljava/util/ArrayList;-><init>()V

    .line 37
    iput-object p1, p0, Lao1;->r:Ljava/lang/Object;

    .line 39
    return-void

    .line 40
    :sswitch_27
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 43
    new-instance p1, Ljava/util/concurrent/atomic/AtomicBoolean;

    .line 45
    const/4 v0, 0x0

    .line 46
    invoke-direct {p1, v0}, Ljava/util/concurrent/atomic/AtomicBoolean;-><init>(Z)V

    .line 49
    iput-object p1, p0, Lao1;->d:Ljava/lang/Object;

    .line 51
    new-instance p1, Ljava/util/concurrent/ConcurrentHashMap;

    .line 53
    invoke-direct {p1}, Ljava/util/concurrent/ConcurrentHashMap;-><init>()V

    .line 56
    new-instance p1, Ljava/util/concurrent/ConcurrentHashMap;

    .line 58
    invoke-direct {p1}, Ljava/util/concurrent/ConcurrentHashMap;-><init>()V

    .line 61
    iput-object p1, p0, Lao1;->g:Ljava/lang/Object;

    .line 63
    new-instance p1, Ljava/util/concurrent/ConcurrentHashMap;

    .line 65
    invoke-direct {p1}, Ljava/util/concurrent/ConcurrentHashMap;-><init>()V

    .line 68
    new-instance p1, Ljava/util/concurrent/ConcurrentHashMap;

    .line 70
    invoke-direct {p1}, Ljava/util/concurrent/ConcurrentHashMap;-><init>()V

    .line 73
    iput-object p1, p0, Lao1;->r:Ljava/lang/Object;

    .line 75
    return-void

    .line 76
    :sswitch_4b
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 79
    new-instance p1, Lce3;

    .line 81
    const-string v0, ""

    .line 83
    const-wide/16 v1, 0x0

    .line 85
    const/4 v3, 0x0

    .line 86
    invoke-direct {p1, v0, v1, v2, v3}, Lce3;-><init>(Ljava/lang/String;JLjava/util/HashMap;)V

    .line 89
    iput-object p1, p0, Lao1;->d:Ljava/lang/Object;

    .line 91
    new-instance p1, Lce3;

    .line 93
    invoke-direct {p1, v0, v1, v2, v3}, Lce3;-><init>(Ljava/lang/String;JLjava/util/HashMap;)V

    .line 96
    iput-object p1, p0, Lao1;->g:Ljava/lang/Object;

    .line 98
    new-instance p1, Ljava/util/ArrayList;

    .line 100
    invoke-direct {p1}, Ljava/util/ArrayList;-><init>()V

    .line 103
    iput-object p1, p0, Lao1;->r:Ljava/lang/Object;

    .line 105
    return-void

    .line 106
    :sswitch_69
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 109
    sget-object p1, Ljava/util/Collections;->EMPTY_LIST:Ljava/util/List;

    .line 111
    iput-object p1, p0, Lao1;->d:Ljava/lang/Object;

    .line 113
    iput-object p1, p0, Lao1;->g:Ljava/lang/Object;

    .line 115
    return-void

    .line 116
    nop

    .line 117
    :sswitch_data_74
    .sparse-switch
        0x8 -> :sswitch_69
        0xa -> :sswitch_4b
        0x15 -> :sswitch_27
    .end sparse-switch
.end method

.method public synthetic constructor <init>(IZ)V
    .registers 3

    .line 167
    iput p1, p0, Lao1;->a:I

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public constructor <init>(Landroid/app/Activity;)V
    .registers 3

    const/16 v0, 0xd

    iput v0, p0, Lao1;->a:I

    .line 119
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    const/4 v0, 0x0

    iput-object v0, p0, Lao1;->r:Ljava/lang/Object;

    iput-object p1, p0, Lao1;->d:Ljava/lang/Object;

    const-string v0, "window"

    invoke-virtual {p1, v0}, Landroid/app/Activity;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Landroid/view/WindowManager;

    iput-object p1, p0, Lao1;->g:Ljava/lang/Object;

    return-void
.end method

.method public constructor <init>(Landroid/content/Context;Landroid/content/res/TypedArray;)V
    .registers 4

    const/4 v0, 0x6

    iput v0, p0, Lao1;->a:I

    .line 150
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 151
    iput-object p1, p0, Lao1;->d:Ljava/lang/Object;

    .line 152
    iput-object p2, p0, Lao1;->g:Ljava/lang/Object;

    return-void
.end method

.method public constructor <init>(Landroid/content/Context;Landroid/location/LocationManager;)V
    .registers 4

    const/4 v0, 0x7

    iput v0, p0, Lao1;->a:I

    .line 153
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 154
    new-instance v0, Lhz2;

    .line 155
    invoke-direct {v0}, Ljava/lang/Object;-><init>()V

    .line 156
    iput-object v0, p0, Lao1;->r:Ljava/lang/Object;

    .line 157
    iput-object p1, p0, Lao1;->d:Ljava/lang/Object;

    .line 158
    iput-object p2, p0, Lao1;->g:Ljava/lang/Object;

    return-void
.end method

.method public constructor <init>(Landroid/content/Context;Ldx3;)V
    .registers 7

    const/16 v0, 0x11

    iput v0, p0, Lao1;->a:I

    .line 120
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    new-instance v0, Ljava/util/concurrent/atomic/AtomicLong;

    const-wide/16 v1, -0x1

    invoke-direct {v0, v1, v2}, Ljava/util/concurrent/atomic/AtomicLong;-><init>(J)V

    iput-object v0, p0, Lao1;->r:Ljava/lang/Object;

    .line 121
    new-instance v0, Ldv2;

    const-string v1, "measurement:api"

    invoke-direct {v0, v1}, Ldv2;-><init>(Ljava/lang/String;)V

    .line 122
    new-instance v1, Ljd3;

    .line 123
    sget-object v2, Ljd3;->A:Lz9;

    sget-object v3, Lnx0;->c:Lnx0;

    invoke-direct {v1, p1, v2, v0, v3}, Lox0;-><init>(Landroid/content/Context;Lz9;Lw7;Lnx0;)V

    .line 124
    iput-object v1, p0, Lao1;->g:Ljava/lang/Object;

    iput-object p2, p0, Lao1;->d:Ljava/lang/Object;

    return-void
.end method

.method public constructor <init>(Landroid/net/ConnectivityManager;Lyt2;)V
    .registers 4

    const/4 v0, 0x1

    iput v0, p0, Lao1;->a:I

    .line 159
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 160
    iput-object p1, p0, Lao1;->d:Ljava/lang/Object;

    .line 161
    iput-object p2, p0, Lao1;->g:Ljava/lang/Object;

    .line 162
    new-instance p2, Lh5;

    const/4 v0, 0x4

    invoke-direct {p2, p0, v0}, Lh5;-><init>(Ljava/lang/Object;I)V

    iput-object p2, p0, Lao1;->r:Ljava/lang/Object;

    .line 163
    new-instance p0, Landroid/net/NetworkRequest$Builder;

    invoke-direct {p0}, Landroid/net/NetworkRequest$Builder;-><init>()V

    const/16 v0, 0xc

    .line 164
    invoke-virtual {p0, v0}, Landroid/net/NetworkRequest$Builder;->addCapability(I)Landroid/net/NetworkRequest$Builder;

    move-result-object p0

    .line 165
    invoke-virtual {p0}, Landroid/net/NetworkRequest$Builder;->build()Landroid/net/NetworkRequest;

    move-result-object p0

    .line 166
    invoke-virtual {p1, p0, p2}, Landroid/net/ConnectivityManager;->registerNetworkCallback(Landroid/net/NetworkRequest;Landroid/net/ConnectivityManager$NetworkCallback;)V

    return-void
.end method

.method public constructor <init>(Landroid/widget/LinearLayout;Landroid/widget/LinearLayout;Landroid/widget/ImageView;Lcom/jimbovpn/jimbo2023/app/ui/cv/TextViewMedium;)V
    .registers 5

    const/4 p2, 0x3

    iput p2, p0, Lao1;->a:I

    .line 146
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 147
    iput-object p1, p0, Lao1;->d:Ljava/lang/Object;

    .line 148
    iput-object p3, p0, Lao1;->g:Ljava/lang/Object;

    .line 149
    iput-object p4, p0, Lao1;->r:Ljava/lang/Object;

    return-void
.end method

.method public constructor <init>(Landroidx/work/impl/foreground/SystemForegroundService;)V
    .registers 3

    const/4 v0, 0x5

    iput v0, p0, Lao1;->a:I

    .line 143
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 144
    new-instance v0, Ldc1;

    invoke-direct {v0, p1}, Ldc1;-><init>(Lac1;)V

    iput-object v0, p0, Lao1;->d:Ljava/lang/Object;

    .line 145
    new-instance p1, Landroid/os/Handler;

    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;

    move-result-object v0

    invoke-direct {p1, v0}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V

    iput-object p1, p0, Lao1;->g:Ljava/lang/Object;

    return-void
.end method

.method public constructor <init>(Lce3;)V
    .registers 3

    const/16 v0, 0xa

    iput v0, p0, Lao1;->a:I

    .line 131
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lao1;->d:Ljava/lang/Object;

    invoke-virtual {p1}, Lce3;->a()Lce3;

    move-result-object p1

    iput-object p1, p0, Lao1;->g:Ljava/lang/Object;

    new-instance p1, Ljava/util/ArrayList;

    .line 132
    invoke-direct {p1}, Ljava/util/ArrayList;-><init>()V

    iput-object p1, p0, Lao1;->r:Ljava/lang/Object;

    return-void
.end method

.method public constructor <init>(Ldg3;Ljava/lang/String;)V
    .registers 5

    const/16 v0, 0x14

    iput v0, p0, Lao1;->a:I

    .line 125
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 126
    sget-object v0, Lwl;->c:Lvl;

    .line 127
    iput-object v0, p0, Lao1;->d:Ljava/lang/Object;

    new-instance v0, La63;

    const/16 v1, 0x16

    invoke-direct {v0, v1, p0, p1}, La63;-><init>(ILjava/lang/Object;Ljava/lang/Object;)V

    .line 128
    invoke-static {v0}, Lwo3;->s(Lks2;)Lks2;

    move-result-object p1

    iput-object p1, p0, Lao1;->g:Ljava/lang/Object;

    new-instance p1, La63;

    const/16 v0, 0x15

    invoke-direct {p1, v0, p0, p2}, La63;-><init>(ILjava/lang/Object;Ljava/lang/Object;)V

    .line 129
    invoke-static {p1}, Lwo3;->s(Lks2;)Lks2;

    move-result-object p1

    iput-object p1, p0, Lao1;->r:Ljava/lang/Object;

    return-void
.end method

.method public synthetic constructor <init>(Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/Object;I)V
    .registers 5

    .line 117
    iput p4, p0, Lao1;->a:I

    iput-object p1, p0, Lao1;->d:Ljava/lang/Object;

    iput-object p2, p0, Lao1;->g:Ljava/lang/Object;

    iput-object p3, p0, Lao1;->r:Ljava/lang/Object;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public synthetic constructor <init>(Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/Object;IZ)V
    .registers 6

    .line 118
    iput p4, p0, Lao1;->a:I

    iput-object p1, p0, Lao1;->r:Ljava/lang/Object;

    iput-object p2, p0, Lao1;->d:Ljava/lang/Object;

    iput-object p3, p0, Lao1;->g:Ljava/lang/Object;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public constructor <init>(Lx64;Ljava/lang/String;Ljava/util/ArrayList;)V
    .registers 5

    const/16 v0, 0x16

    iput v0, p0, Lao1;->a:I

    .line 130
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p2, p0, Lao1;->d:Ljava/lang/Object;

    iput-object p3, p0, Lao1;->r:Ljava/lang/Object;

    iput-object p1, p0, Lao1;->g:Ljava/lang/Object;

    return-void
.end method

.method public constructor <init>(Lz22;Lyt2;)V
    .registers 4

    const/4 v0, 0x2

    iput v0, p0, Lao1;->a:I

    .line 133
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 134
    iput-object p1, p0, Lao1;->d:Ljava/lang/Object;

    .line 135
    iput-object p2, p0, Lao1;->g:Ljava/lang/Object;

    .line 136
    sget p1, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 p2, 0x1a

    if-lt p1, p2, :cond_2a

    sget-boolean v0, Ld;->a:Z

    if-eqz v0, :cond_15

    goto :goto_2c

    :cond_15
    if-eq p1, p2, :cond_23

    const/16 p2, 0x1b

    if-ne p1, p2, :cond_1c

    goto :goto_23

    .line 137
    :cond_1c
    new-instance p1, Lw31;

    const/4 p2, 0x1

    invoke-direct {p1, p2}, Lw31;-><init>(Z)V

    goto :goto_32

    .line 138
    :cond_23
    :goto_23
    new-instance p1, Lto0;

    const/4 p2, 0x3

    .line 139
    invoke-direct {p1, p2}, Lto0;-><init>(I)V

    goto :goto_32

    .line 140
    :cond_2a
    sget-boolean p1, Ld;->a:Z

    .line 141
    :goto_2c
    new-instance p1, Lw31;

    const/4 p2, 0x0

    invoke-direct {p1, p2}, Lw31;-><init>(Z)V

    .line 142
    :goto_32
    iput-object p1, p0, Lao1;->r:Ljava/lang/Object;

    return-void
.end method

.method public static final b(Lao1;Landroid/net/Network;Z)V
    .registers 10

    .line 1
    iget-object v0, p0, Lao1;->d:Ljava/lang/Object;

    .line 3
    check-cast v0, Landroid/net/ConnectivityManager;

    .line 5
    invoke-virtual {v0}, Landroid/net/ConnectivityManager;->getAllNetworks()[Landroid/net/Network;

    .line 8
    move-result-object v0

    .line 9
    array-length v1, v0

    .line 10
    const/4 v2, 0x0

    .line 11
    move v3, v2

    .line 12
    :goto_b
    if-ge v3, v1, :cond_34

    .line 14
    aget-object v4, v0, v3

    .line 16
    invoke-static {v4, p1}, Lq51;->c(Ljava/lang/Object;Ljava/lang/Object;)Z

    .line 19
    move-result v5

    .line 20
    const/4 v6, 0x1

    .line 21
    if-eqz v5, :cond_18

    .line 23
    move v4, p2

    .line 24
    goto :goto_2d

    .line 25
    :cond_18
    iget-object v5, p0, Lao1;->d:Ljava/lang/Object;

    .line 27
    check-cast v5, Landroid/net/ConnectivityManager;

    .line 29
    invoke-virtual {v5, v4}, Landroid/net/ConnectivityManager;->getNetworkCapabilities(Landroid/net/Network;)Landroid/net/NetworkCapabilities;

    .line 32
    move-result-object v4

    .line 33
    if-eqz v4, :cond_2c

    .line 35
    const/16 v5, 0xc

    .line 37
    invoke-virtual {v4, v5}, Landroid/net/NetworkCapabilities;->hasCapability(I)Z

    .line 40
    move-result v4

    .line 41
    if-eqz v4, :cond_2c

    .line 43
    move v4, v6

    .line 44
    goto :goto_2d

    .line 45
    :cond_2c
    move v4, v2

    .line 46
    :goto_2d
    if-eqz v4, :cond_31

    .line 48
    move v2, v6

    .line 49
    goto :goto_34

    .line 50
    :cond_31
    add-int/lit8 v3, v3, 0x1

    .line 52
    goto :goto_b

    .line 53
    :cond_34
    :goto_34
    iget-object p0, p0, Lao1;->g:Ljava/lang/Object;

    .line 55
    check-cast p0, Lyt2;

    .line 57
    iget-object p1, p0, Lyt2;->d:Ljava/lang/ref/WeakReference;

    .line 59
    invoke-virtual {p1}, Ljava/lang/ref/Reference;->get()Ljava/lang/Object;

    .line 62
    move-result-object p1

    .line 63
    check-cast p1, Lz22;

    .line 65
    if-eqz p1, :cond_47

    .line 67
    iput-boolean v2, p0, Lyt2;->r:Z

    .line 69
    sget-object p1, Lj13;->a:Lj13;

    .line 71
    goto :goto_48

    .line 72
    :cond_47
    const/4 p1, 0x0

    .line 73
    :goto_48
    if-nez p1, :cond_4d

    .line 75
    invoke-virtual {p0}, Lyt2;->a()V

    .line 78
    :cond_4d
    return-void
.end method

.method public static c(Lm31;Ljava/lang/Throwable;)Lxj0;
    .registers 6

    .line 1
    new-instance v0, Lxj0;

    .line 3
    instance-of v1, p1, Lcoil/request/NullRequestDataException;

    .line 5
    if-eqz v1, :cond_1a

    .line 7
    invoke-virtual {p0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 10
    iget-object v1, p0, Lm31;->E:Lla0;

    .line 12
    iget-object v2, v1, Lla0;->l:Landroid/graphics/drawable/Drawable;

    .line 14
    sget-object v3, Lj;->a:Lla0;

    .line 16
    if-nez v2, :cond_24

    .line 18
    iget-object v2, p0, Lm31;->C:Ljava/lang/Integer;

    .line 20
    iget-object v1, v1, Lla0;->k:Landroid/graphics/drawable/Drawable;

    .line 22
    invoke-static {p0, v2, v1}, Lj;->b(Lm31;Ljava/lang/Integer;Landroid/graphics/drawable/Drawable;)Landroid/graphics/drawable/Drawable;

    .line 25
    move-result-object v2

    .line 26
    goto :goto_24

    .line 27
    :cond_1a
    iget-object v1, p0, Lm31;->C:Ljava/lang/Integer;

    .line 29
    iget-object v2, p0, Lm31;->E:Lla0;

    .line 31
    iget-object v2, v2, Lla0;->k:Landroid/graphics/drawable/Drawable;

    .line 33
    invoke-static {p0, v1, v2}, Lj;->b(Lm31;Ljava/lang/Integer;Landroid/graphics/drawable/Drawable;)Landroid/graphics/drawable/Drawable;

    .line 36
    move-result-object v2

    .line 37
    :cond_24
    :goto_24
    invoke-direct {v0, v2, p0, p1}, Lxj0;-><init>(Landroid/graphics/drawable/Drawable;Lm31;Ljava/lang/Throwable;)V

    .line 40
    return-object v0
.end method

.method public static i(Lgc2;Ljava/lang/String;)Lic2;
    .registers 5

    .line 1
    move-object v0, p0

    .line 2
    check-cast v0, Lic2;

    .line 4
    iget-object v1, v0, Lic2;->c:Ljava/lang/String;

    .line 6
    invoke-virtual {p1, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    .line 9
    move-result v1

    .line 10
    if-eqz v1, :cond_c

    .line 12
    return-object v0

    .line 13
    :cond_c
    invoke-interface {p0}, Lgc2;->a()Ljava/util/List;

    .line 16
    move-result-object p0

    .line 17
    invoke-interface {p0}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    .line 20
    move-result-object p0

    .line 21
    :cond_14
    :goto_14
    invoke-interface {p0}, Ljava/util/Iterator;->hasNext()Z

    .line 24
    move-result v0

    .line 25
    if-eqz v0, :cond_3e

    .line 27
    invoke-interface {p0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    .line 30
    move-result-object v0

    .line 31
    check-cast v0, Lkc2;

    .line 33
    instance-of v1, v0, Lic2;

    .line 35
    if-nez v1, :cond_25

    .line 37
    goto :goto_14

    .line 38
    :cond_25
    move-object v1, v0

    .line 39
    check-cast v1, Lic2;

    .line 41
    iget-object v2, v1, Lic2;->c:Ljava/lang/String;

    .line 43
    invoke-virtual {p1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    .line 46
    move-result v2

    .line 47
    if-eqz v2, :cond_31

    .line 49
    return-object v1

    .line 50
    :cond_31
    instance-of v1, v0, Lgc2;

    .line 52
    if-eqz v1, :cond_14

    .line 54
    check-cast v0, Lgc2;

    .line 56
    invoke-static {v0, p1}, Lao1;->i(Lgc2;Ljava/lang/String;)Lic2;

    .line 59
    move-result-object v0

    .line 60
    if-eqz v0, :cond_14

    .line 62
    return-object v0

    .line 63
    :cond_3e
    const/4 p0, 0x0

    .line 64
    return-object p0
.end method

.method public static k(Ljava/io/InputStream;)Lao1;
    .registers 6

    .line 1
    new-instance v0, Lvd2;

    .line 3
    invoke-direct {v0}, Ljava/lang/Object;-><init>()V

    .line 6
    const/4 v1, 0x0

    .line 7
    iput-object v1, v0, Lvd2;->a:Lao1;

    .line 9
    iput-object v1, v0, Lvd2;->b:Lgc2;

    .line 11
    const/4 v2, 0x0

    .line 12
    iput-boolean v2, v0, Lvd2;->c:Z

    .line 14
    iput-boolean v2, v0, Lvd2;->e:Z

    .line 16
    iput-object v1, v0, Lvd2;->f:Ltd2;

    .line 18
    iput-object v1, v0, Lvd2;->g:Ljava/lang/StringBuilder;

    .line 20
    iput-boolean v2, v0, Lvd2;->h:Z

    .line 22
    iput-object v1, v0, Lvd2;->i:Ljava/lang/StringBuilder;

    .line 24
    const-string v1, "Exception thrown closing input stream"

    .line 26
    const-string v2, "SVGParser"

    .line 28
    invoke-virtual {p0}, Ljava/io/InputStream;->markSupported()Z

    .line 31
    move-result v3

    .line 32
    if-nez v3, :cond_27

    .line 34
    new-instance v3, Ljava/io/BufferedInputStream;

    .line 36
    invoke-direct {v3, p0}, Ljava/io/BufferedInputStream;-><init>(Ljava/io/InputStream;)V

    .line 39
    move-object p0, v3

    .line 40
    :cond_27
    const/4 v3, 0x3

    .line 41
    :try_start_28
    invoke-virtual {p0, v3}, Ljava/io/InputStream;->mark(I)V

    .line 44
    invoke-virtual {p0}, Ljava/io/InputStream;->read()I

    .line 47
    move-result v3

    .line 48
    invoke-virtual {p0}, Ljava/io/InputStream;->read()I

    .line 51
    move-result v4

    .line 52
    shl-int/lit8 v4, v4, 0x8

    .line 54
    add-int/2addr v3, v4

    .line 55
    invoke-virtual {p0}, Ljava/io/InputStream;->reset()V

    .line 58
    const v4, 0x8b1f

    .line 61
    if-ne v3, v4, :cond_49

    .line 63
    new-instance v3, Ljava/io/BufferedInputStream;

    .line 65
    new-instance v4, Ljava/util/zip/GZIPInputStream;

    .line 67
    invoke-direct {v4, p0}, Ljava/util/zip/GZIPInputStream;-><init>(Ljava/io/InputStream;)V

    .line 70
    invoke-direct {v3, v4}, Ljava/io/BufferedInputStream;-><init>(Ljava/io/InputStream;)V
    :try_end_48
    .catch Ljava/io/IOException; {:try_start_28 .. :try_end_48} :catch_49

    .line 73
    move-object p0, v3

    .line 74
    :catch_49
    :cond_49
    const/16 v3, 0x1000

    .line 76
    :try_start_4b
    invoke-virtual {p0, v3}, Ljava/io/InputStream;->mark(I)V

    .line 79
    invoke-virtual {v0, p0}, Lvd2;->B(Ljava/io/InputStream;)V
    :try_end_51
    .catchall {:try_start_4b .. :try_end_51} :catchall_5b

    .line 82
    :try_start_51
    invoke-virtual {p0}, Ljava/io/InputStream;->close()V
    :try_end_54
    .catch Ljava/io/IOException; {:try_start_51 .. :try_end_54} :catch_55

    .line 85
    goto :goto_58

    .line 86
    :catch_55
    invoke-static {v2, v1}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I

    .line 89
    :goto_58
    iget-object p0, v0, Lvd2;->a:Lao1;

    .line 91
    return-object p0

    .line 92
    :catchall_5b
    move-exception v0

    .line 93
    :try_start_5c
    invoke-virtual {p0}, Ljava/io/InputStream;->close()V
    :try_end_5f
    .catch Ljava/io/IOException; {:try_start_5c .. :try_end_5f} :catch_60

    .line 96
    goto :goto_63

    .line 97
    :catch_60
    invoke-static {v2, v1}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I

    .line 100
    :goto_63
    throw v0
.end method

.method public static l(Lm31;Landroid/graphics/Bitmap$Config;)Z
    .registers 2

    .line 1
    invoke-static {p1}, Lb51;->k(Landroid/graphics/Bitmap$Config;)Z

    .line 4
    move-result p1

    .line 5
    if-nez p1, :cond_7

    .line 7
    goto :goto_22

    .line 8
    :cond_7
    iget-boolean p1, p0, Lm31;->n:Z

    .line 10
    if-nez p1, :cond_c

    .line 12
    goto :goto_20

    .line 13
    :cond_c
    iget-object p0, p0, Lm31;->c:Lq31;

    .line 15
    instance-of p1, p0, Lq31;

    .line 17
    if-eqz p1, :cond_22

    .line 19
    iget-object p0, p0, Lq31;->d:Landroid/widget/ImageView;

    .line 21
    invoke-virtual {p0}, Landroid/view/View;->isAttachedToWindow()Z

    .line 24
    move-result p1

    .line 25
    if-eqz p1, :cond_22

    .line 27
    invoke-virtual {p0}, Landroid/view/View;->isHardwareAccelerated()Z

    .line 30
    move-result p0

    .line 31
    if-nez p0, :cond_22

    .line 33
    :goto_20
    const/4 p0, 0x0

    .line 34
    return p0

    .line 35
    :cond_22
    :goto_22
    const/4 p0, 0x1

    .line 36
    return p0
.end method

.method public static m(Landroid/content/Context;Landroid/util/AttributeSet;[II)Lao1;
    .registers 6

    .line 1
    new-instance v0, Lao1;

    .line 3
    const/4 v1, 0x0

    .line 4
    invoke-virtual {p0, p1, p2, p3, v1}, Landroid/content/Context;->obtainStyledAttributes(Landroid/util/AttributeSet;[III)Landroid/content/res/TypedArray;

    .line 7
    move-result-object p1

    .line 8
    invoke-direct {v0, p0, p1}, Lao1;-><init>(Landroid/content/Context;Landroid/content/res/TypedArray;)V

    .line 11
    return-object v0
.end method


# virtual methods
.method public a(Ljava/lang/String;ILjava/lang/Throwable;[BLjava/util/Map;)V
    .registers 14

    .line 1
    iget p1, p0, Lao1;->a:I

    .line 3
    const/16 v0, 0xc8

    .line 5
    const/16 v1, 0xcc

    .line 7
    sparse-switch p1, :sswitch_data_188

    .line 10
    iget-object p1, p0, Lao1;->g:Ljava/lang/Object;

    .line 12
    check-cast p1, La74;

    .line 14
    iget-wide v2, p1, La74;->a:J

    .line 16
    iget-object p1, p0, Lao1;->r:Ljava/lang/Object;

    .line 18
    check-cast p1, Lx64;

    .line 20
    iget-object p0, p0, Lao1;->d:Ljava/lang/Object;

    .line 22
    check-cast p0, Ljava/lang/String;

    .line 24
    invoke-virtual {p1}, Lx64;->d()Ltw3;

    .line 27
    move-result-object p5

    .line 28
    invoke-virtual {p5}, Ltw3;->x()V

    .line 31
    invoke-virtual {p1}, Lx64;->m0()V

    .line 34
    const/4 p5, 0x0

    .line 35
    if-nez p4, :cond_2b

    .line 37
    :try_start_24
    new-array p4, p5, [B

    .line 39
    goto :goto_2b

    .line 40
    :catchall_27
    move-exception v0

    .line 41
    move-object p0, v0

    .line 42
    goto/16 :goto_a7

    .line 44
    :cond_2b
    :goto_2b
    if-eq p2, v0, :cond_30

    .line 46
    if-ne p2, v1, :cond_6b

    .line 48
    move p2, v1

    .line 49
    :cond_30
    if-nez p3, :cond_6b

    .line 51
    iget-object p3, p1, Lx64;->g:Lam3;

    .line 53
    invoke-static {p3}, Lx64;->U(Lf64;)V

    .line 56
    invoke-static {v2, v3}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    .line 59
    move-result-object p4

    .line 60
    invoke-virtual {p3, p4}, Lam3;->E(Ljava/lang/Long;)V

    .line 63
    invoke-virtual {p1}, Lx64;->b()Lku3;

    .line 66
    move-result-object p3

    .line 67
    iget-object p3, p3, Lku3;->D:Lfu3;

    .line 69
    const-string p4, "Successfully uploaded batch from upload queue. appId, status"

    .line 71
    invoke-static {p2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    .line 74
    move-result-object p2

    .line 75
    invoke-virtual {p3, p0, p4, p2}, Lfu3;->c(Ljava/lang/Object;Ljava/lang/String;Ljava/lang/Object;)V

    .line 78
    iget-object p2, p1, Lx64;->d:Lxu3;

    .line 80
    invoke-static {p2}, Lx64;->U(Lf64;)V

    .line 83
    invoke-virtual {p2}, Lxu3;->B()Z

    .line 86
    move-result p2

    .line 87
    if-eqz p2, :cond_67

    .line 89
    iget-object p2, p1, Lx64;->g:Lam3;

    .line 91
    invoke-static {p2}, Lx64;->U(Lf64;)V

    .line 94
    invoke-virtual {p2, p0}, Lam3;->D(Ljava/lang/String;)Z

    .line 97
    move-result p2

    .line 98
    if-eqz p2, :cond_67

    .line 100
    invoke-virtual {p1, p0}, Lx64;->t(Ljava/lang/String;)V

    .line 103
    goto :goto_a1

    .line 104
    :cond_67
    invoke-virtual {p1}, Lx64;->N()V

    .line 107
    goto :goto_a1

    .line 108
    :cond_6b
    new-instance v0, Ljava/lang/String;

    .line 110
    sget-object v1, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    .line 112
    invoke-direct {v0, p4, v1}, Ljava/lang/String;-><init>([BLjava/nio/charset/Charset;)V

    .line 115
    invoke-virtual {v0}, Ljava/lang/String;->length()I

    .line 118
    move-result p4

    .line 119
    const/16 v1, 0x20

    .line 121
    invoke-static {v1, p4}, Ljava/lang/Math;->min(II)I

    .line 124
    move-result p4

    .line 125
    invoke-virtual {v0, p5, p4}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    .line 128
    move-result-object p4

    .line 129
    invoke-virtual {p1}, Lx64;->b()Lku3;

    .line 132
    move-result-object v0

    .line 133
    iget-object v0, v0, Lku3;->A:Lfu3;

    .line 135
    const-string v1, "Network upload failed. Will retry later. appId, status, error"

    .line 137
    invoke-static {p2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    .line 140
    move-result-object p2

    .line 141
    if-nez p3, :cond_8f

    .line 143
    move-object p3, p4

    .line 144
    :cond_8f
    invoke-virtual {v0, v1, p0, p2, p3}, Lfu3;->d(Ljava/lang/String;Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/Object;)V

    .line 147
    iget-object p0, p1, Lx64;->g:Lam3;

    .line 149
    invoke-static {p0}, Lx64;->U(Lf64;)V

    .line 152
    invoke-static {v2, v3}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    .line 155
    move-result-object p2

    .line 156
    invoke-virtual {p0, p2}, Lam3;->J(Ljava/lang/Long;)V

    .line 159
    invoke-virtual {p1}, Lx64;->N()V
    :try_end_a1
    .catchall {:try_start_24 .. :try_end_a1} :catchall_27

    .line 162
    :goto_a1
    iput-boolean p5, p1, Lx64;->J:Z

    .line 164
    invoke-virtual {p1}, Lx64;->O()V

    .line 167
    return-void

    .line 168
    :goto_a7
    iput-boolean p5, p1, Lx64;->J:Z

    .line 170
    invoke-virtual {p1}, Lx64;->O()V

    .line 173
    throw p0

    .line 174
    :sswitch_ad
    iget-object p1, p0, Lao1;->g:Ljava/lang/Object;

    .line 176
    move-object v0, p1

    .line 177
    check-cast v0, Lx64;

    .line 179
    iget-object p1, p0, Lao1;->d:Ljava/lang/Object;

    .line 181
    move-object v5, p1

    .line 182
    check-cast v5, Ljava/lang/String;

    .line 184
    iget-object p0, p0, Lao1;->r:Ljava/lang/Object;

    .line 186
    move-object v6, p0

    .line 187
    check-cast v6, Ljava/util/ArrayList;

    .line 189
    const/4 v1, 0x1

    .line 190
    move v2, p2

    .line 191
    move-object v3, p3

    .line 192
    move-object v4, p4

    .line 193
    move-object v7, p5

    .line 194
    invoke-virtual/range {v0 .. v7}, Lx64;->z(ZILjava/lang/Throwable;[BLjava/lang/String;Ljava/util/List;Ljava/util/Map;)V

    .line 197
    return-void

    .line 198
    :sswitch_c5
    move v2, p2

    .line 199
    move-object v3, p3

    .line 200
    iget-object p1, p0, Lao1;->d:Ljava/lang/Object;

    .line 202
    check-cast p1, Li14;

    .line 204
    invoke-virtual {p1}, Lnr3;->x()V

    .line 207
    iget-object p2, p0, Lao1;->r:Ljava/lang/Object;

    .line 209
    check-cast p2, Lx54;

    .line 211
    if-eq v2, v0, :cond_dd

    .line 213
    if-eq v2, v1, :cond_dd

    .line 215
    const/16 p3, 0x130

    .line 217
    if-ne v2, p3, :cond_db

    .line 219
    goto :goto_de

    .line 220
    :cond_db
    move p3, v2

    .line 221
    goto :goto_f9

    .line 222
    :cond_dd
    move p3, v2

    .line 223
    :goto_de
    if-nez v3, :cond_f9

    .line 225
    iget-object p3, p1, Lpl;->d:Ljava/lang/Object;

    .line 227
    check-cast p3, Ldx3;

    .line 229
    iget-object p3, p3, Ldx3;->u:Lku3;

    .line 231
    invoke-static {p3}, Ldx3;->m(Lqy3;)V

    .line 234
    iget-object p3, p3, Lku3;->D:Lfu3;

    .line 236
    iget-wide p4, p2, Lx54;->a:J

    .line 238
    invoke-static {p4, p5}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    .line 241
    move-result-object p4

    .line 242
    const-string p5, "[sgtm] Upload succeeded for row_id"

    .line 244
    invoke-virtual {p3, p5, p4}, Lfu3;->b(Ljava/lang/String;Ljava/lang/Object;)V

    .line 247
    sget-object p3, Lu14;->zzb:Lu14;

    .line 249
    goto :goto_135

    .line 250
    :cond_f9
    :goto_f9
    iget-object p4, p1, Lpl;->d:Ljava/lang/Object;

    .line 252
    check-cast p4, Ldx3;

    .line 254
    iget-object p4, p4, Ldx3;->u:Lku3;

    .line 256
    invoke-static {p4}, Ldx3;->m(Lqy3;)V

    .line 259
    iget-object p4, p4, Lku3;->y:Lfu3;

    .line 261
    iget-wide v0, p2, Lx54;->a:J

    .line 263
    invoke-static {v0, v1}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    .line 266
    move-result-object p5

    .line 267
    invoke-static {p3}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    .line 270
    move-result-object v0

    .line 271
    const-string v1, "[sgtm] Upload failed for row_id. response, exception"

    .line 273
    invoke-virtual {p4, v1, p5, v0, v3}, Lfu3;->d(Ljava/lang/String;Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/Object;)V

    .line 276
    sget-object p4, Lus3;->u:Lts3;

    .line 278
    const/4 p5, 0x0

    .line 279
    invoke-virtual {p4, p5}, Lts3;->a(Ljava/lang/Object;)Ljava/lang/Object;

    .line 282
    move-result-object p4

    .line 283
    check-cast p4, Ljava/lang/String;

    .line 285
    const-string p5, ","

    .line 287
    invoke-virtual {p4, p5}, Ljava/lang/String;->split(Ljava/lang/String;)[Ljava/lang/String;

    .line 290
    move-result-object p4

    .line 291
    invoke-static {p4}, Ljava/util/Arrays;->asList([Ljava/lang/Object;)Ljava/util/List;

    .line 294
    move-result-object p4

    .line 295
    invoke-static {p3}, Ljava/lang/String;->valueOf(I)Ljava/lang/String;

    .line 298
    move-result-object p3

    .line 299
    invoke-interface {p4, p3}, Ljava/util/List;->contains(Ljava/lang/Object;)Z

    .line 302
    move-result p3

    .line 303
    if-eqz p3, :cond_133

    .line 305
    sget-object p3, Lu14;->zzd:Lu14;

    .line 307
    goto :goto_135

    .line 308
    :cond_133
    sget-object p3, Lu14;->zzc:Lu14;

    .line 310
    :goto_135
    iget-object p0, p0, Lao1;->g:Ljava/lang/Object;

    .line 312
    check-cast p0, Ljava/util/concurrent/atomic/AtomicReference;

    .line 314
    iget-object p4, p1, Lpl;->d:Ljava/lang/Object;

    .line 316
    check-cast p4, Ldx3;

    .line 318
    invoke-virtual {p4}, Ldx3;->p()Lf44;

    .line 321
    move-result-object v1

    .line 322
    new-instance v2, Lqh3;

    .line 324
    iget-wide v3, p2, Lx54;->a:J

    .line 326
    invoke-virtual {p3}, Lu14;->zza()I

    .line 329
    move-result v5

    .line 330
    iget-wide v6, p2, Lx54;->u:J

    .line 332
    invoke-direct/range {v2 .. v7}, Lqh3;-><init>(JIJ)V

    .line 335
    move-wide p4, v3

    .line 336
    invoke-virtual {v1}, Lnr3;->x()V

    .line 339
    invoke-virtual {v1}, Lxs3;->y()V

    .line 342
    const/4 p2, 0x1

    .line 343
    invoke-virtual {v1, p2}, Lf44;->N(Z)Ln84;

    .line 346
    move-result-object p2

    .line 347
    new-instance v0, Ld72;

    .line 349
    const/16 v4, 0x10

    .line 351
    const/4 v5, 0x0

    .line 352
    move-object v3, v2

    .line 353
    move-object v2, p2

    .line 354
    invoke-direct/range {v0 .. v5}, Ld72;-><init>(Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/Object;IZ)V

    .line 357
    invoke-virtual {v1, v0}, Lf44;->L(Ljava/lang/Runnable;)V

    .line 360
    iget-object p1, p1, Lpl;->d:Ljava/lang/Object;

    .line 362
    check-cast p1, Ldx3;

    .line 364
    iget-object p1, p1, Ldx3;->u:Lku3;

    .line 366
    invoke-static {p1}, Ldx3;->m(Lqy3;)V

    .line 369
    iget-object p1, p1, Lku3;->D:Lfu3;

    .line 371
    invoke-static {p4, p5}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    .line 374
    move-result-object p2

    .line 375
    const-string p4, "[sgtm] Updated status for row_id"

    .line 377
    invoke-virtual {p1, p2, p4, p3}, Lfu3;->c(Ljava/lang/Object;Ljava/lang/String;Ljava/lang/Object;)V

    .line 380
    monitor-enter p0

    .line 381
    :try_start_17c
    invoke-virtual {p0, p3}, Ljava/util/concurrent/atomic/AtomicReference;->set(Ljava/lang/Object;)V

    .line 384
    invoke-virtual {p0}, Ljava/lang/Object;->notifyAll()V

    .line 387
    monitor-exit p0

    .line 388
    return-void

    .line 389
    :catchall_184
    move-exception v0

    .line 390
    move-object p1, v0

    .line 391
    monitor-exit p0
    :try_end_187
    .catchall {:try_start_17c .. :try_end_187} :catchall_184

    .line 392
    throw p1

    .line 393
    :sswitch_data_188
    .sparse-switch
        0x13 -> :sswitch_c5
        0x16 -> :sswitch_ad
    .end sparse-switch
.end method

.method public accept(Ljava/lang/Object;Ljava/lang/Object;)V
    .registers 5

    .line 1
    check-cast p2, Lcom/google/android/gms/tasks/TaskCompletionSource;

    .line 3
    check-cast p1, Lk04;

    .line 5
    invoke-virtual {p1}, Lcm;->getService()Landroid/os/IInterface;

    .line 8
    move-result-object p1

    .line 9
    check-cast p1, Li04;

    .line 11
    new-instance p2, Loz3;

    .line 13
    iget-object v0, p0, Lao1;->d:Ljava/lang/Object;

    .line 15
    check-cast v0, Le04;

    .line 17
    iget-object v1, p0, Lao1;->r:Ljava/lang/Object;

    .line 19
    check-cast v1, Ll20;

    .line 21
    invoke-direct {p2, v0, v1}, Loz3;-><init>(Le04;Ll20;)V

    .line 24
    iget-object p0, p0, Lao1;->g:Ljava/lang/Object;

    .line 26
    check-cast p0, Ljava/lang/String;

    .line 28
    invoke-virtual {p1}, Lfc3;->F()Landroid/os/Parcel;

    .line 31
    move-result-object v0

    .line 32
    invoke-virtual {v0, p0}, Landroid/os/Parcel;->writeString(Ljava/lang/String;)V

    .line 35
    invoke-static {v0, p2}, Len3;->c(Landroid/os/Parcel;Landroid/os/IInterface;)V

    .line 38
    const/16 p0, 0x1c

    .line 40
    invoke-virtual {p1, p0, v0}, Lfc3;->H(ILandroid/os/Parcel;)V

    .line 43
    return-void
.end method

.method public bridge synthetic clone()Ljava/lang/Object;
    .registers 6

    .line 1
    iget v0, p0, Lao1;->a:I

    .line 3
    packed-switch v0, :pswitch_data_38

    .line 6
    invoke-super {p0}, Ljava/lang/Object;->clone()Ljava/lang/Object;

    .line 9
    move-result-object p0

    .line 10
    return-object p0

    .line 11
    :pswitch_a  #0xa
    new-instance v0, Lao1;

    .line 13
    iget-object v1, p0, Lao1;->d:Ljava/lang/Object;

    .line 15
    check-cast v1, Lce3;

    .line 17
    invoke-virtual {v1}, Lce3;->a()Lce3;

    .line 20
    move-result-object v1

    .line 21
    invoke-direct {v0, v1}, Lao1;-><init>(Lce3;)V

    .line 24
    iget-object p0, p0, Lao1;->r:Ljava/lang/Object;

    .line 26
    check-cast p0, Ljava/util/ArrayList;

    .line 28
    invoke-virtual {p0}, Ljava/util/ArrayList;->size()I

    .line 31
    move-result v1

    .line 32
    const/4 v2, 0x0

    .line 33
    :goto_20
    if-ge v2, v1, :cond_36

    .line 35
    invoke-virtual {p0, v2}, Ljava/util/ArrayList;->get(I)Ljava/lang/Object;

    .line 38
    move-result-object v3

    .line 39
    add-int/lit8 v2, v2, 0x1

    .line 41
    check-cast v3, Lce3;

    .line 43
    iget-object v4, v0, Lao1;->r:Ljava/lang/Object;

    .line 45
    check-cast v4, Ljava/util/ArrayList;

    .line 47
    invoke-virtual {v3}, Lce3;->a()Lce3;

    .line 50
    move-result-object v3

    .line 51
    invoke-virtual {v4, v3}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    .line 54
    goto :goto_20

    .line 55
    :cond_36
    return-object v0

    .line 56
    nop

    .line 57
    :pswitch_data_38
    .packed-switch 0xa
        :pswitch_a  #0000000a
    .end packed-switch
.end method

.method public d()Z
    .registers 7

    .line 1
    iget-object p0, p0, Lao1;->d:Ljava/lang/Object;

    .line 3
    check-cast p0, Landroid/net/ConnectivityManager;

    .line 5
    invoke-virtual {p0}, Landroid/net/ConnectivityManager;->getAllNetworks()[Landroid/net/Network;

    .line 8
    move-result-object v0

    .line 9
    array-length v1, v0

    .line 10
    const/4 v2, 0x0

    .line 11
    move v3, v2

    .line 12
    :goto_b
    if-ge v3, v1, :cond_22

    .line 14
    aget-object v4, v0, v3

    .line 16
    invoke-virtual {p0, v4}, Landroid/net/ConnectivityManager;->getNetworkCapabilities(Landroid/net/Network;)Landroid/net/NetworkCapabilities;

    .line 19
    move-result-object v4

    .line 20
    if-eqz v4, :cond_1f

    .line 22
    const/16 v5, 0xc

    .line 24
    invoke-virtual {v4, v5}, Landroid/net/NetworkCapabilities;->hasCapability(I)Z

    .line 27
    move-result v4

    .line 28
    if-eqz v4, :cond_1f

    .line 30
    const/4 p0, 0x1

    .line 31
    return p0

    .line 32
    :cond_1f
    add-int/lit8 v3, v3, 0x1

    .line 34
    goto :goto_b

    .line 35
    :cond_22
    return v2
.end method

.method public e(I)Landroid/content/res/ColorStateList;
    .registers 4

    .line 1
    iget-object v0, p0, Lao1;->g:Ljava/lang/Object;

    .line 3
    check-cast v0, Landroid/content/res/TypedArray;

    .line 5
    invoke-virtual {v0, p1}, Landroid/content/res/TypedArray;->hasValue(I)Z

    .line 8
    move-result v1

    .line 9
    if-eqz v1, :cond_1c

    .line 11
    const/4 v1, 0x0

    .line 12
    invoke-virtual {v0, p1, v1}, Landroid/content/res/TypedArray;->getResourceId(II)I

    .line 15
    move-result v1

    .line 16
    if-eqz v1, :cond_1c

    .line 18
    iget-object p0, p0, Lao1;->d:Ljava/lang/Object;

    .line 20
    check-cast p0, Landroid/content/Context;

    .line 22
    invoke-static {p0, v1}, Le14;->i(Landroid/content/Context;I)Landroid/content/res/ColorStateList;

    .line 25
    move-result-object p0

    .line 26
    if-eqz p0, :cond_1c

    .line 28
    return-object p0

    .line 29
    :cond_1c
    invoke-virtual {v0, p1}, Landroid/content/res/TypedArray;->getColorStateList(I)Landroid/content/res/ColorStateList;

    .line 32
    move-result-object p0

    .line 33
    return-object p0
.end method

.method public f()Lra2;
    .registers 8

    .line 1
    iget-object v0, p0, Lao1;->d:Ljava/lang/Object;

    .line 3
    check-cast v0, Ldc2;

    .line 5
    iget-object v1, v0, Ldc2;->r:Leb2;

    .line 7
    iget-object v0, v0, Ldc2;->s:Leb2;

    .line 9
    const/high16 v2, -0x40800000  # -1.0f

    .line 11
    if-eqz v1, :cond_59

    .line 13
    invoke-virtual {v1}, Leb2;->h()Z

    .line 16
    move-result v3

    .line 17
    if-nez v3, :cond_59

    .line 19
    iget-object v3, v1, Leb2;->d:Lzc2;

    .line 21
    sget-object v4, Lzc2;->percent:Lzc2;

    .line 23
    if-eq v3, v4, :cond_59

    .line 25
    sget-object v5, Lzc2;->em:Lzc2;

    .line 27
    if-eq v3, v5, :cond_59

    .line 29
    sget-object v6, Lzc2;->ex:Lzc2;

    .line 31
    if-ne v3, v6, :cond_21

    .line 33
    goto :goto_59

    .line 34
    :cond_21
    invoke-virtual {v1}, Leb2;->c()F

    .line 37
    move-result v1

    .line 38
    if-eqz v0, :cond_41

    .line 40
    invoke-virtual {v0}, Leb2;->h()Z

    .line 43
    move-result p0

    .line 44
    if-nez p0, :cond_3b

    .line 46
    iget-object p0, v0, Leb2;->d:Lzc2;

    .line 48
    if-eq p0, v4, :cond_3b

    .line 50
    if-eq p0, v5, :cond_3b

    .line 52
    if-ne p0, v6, :cond_36

    .line 54
    goto :goto_3b

    .line 55
    :cond_36
    invoke-virtual {v0}, Leb2;->c()F

    .line 58
    move-result p0

    .line 59
    goto :goto_52

    .line 60
    :cond_3b
    :goto_3b
    new-instance p0, Lra2;

    .line 62
    invoke-direct {p0, v2, v2, v2, v2}, Lra2;-><init>(FFFF)V

    .line 65
    return-object p0

    .line 66
    :cond_41
    iget-object p0, p0, Lao1;->d:Ljava/lang/Object;

    .line 68
    check-cast p0, Ldc2;

    .line 70
    iget-object p0, p0, Loc2;->o:Lra2;

    .line 72
    if-eqz p0, :cond_51

    .line 74
    iget v0, p0, Lra2;->d:F

    .line 76
    mul-float/2addr v0, v1

    .line 77
    iget p0, p0, Lra2;->c:F

    .line 79
    div-float p0, v0, p0

    .line 81
    goto :goto_52

    .line 82
    :cond_51
    move p0, v1

    .line 83
    :goto_52
    new-instance v0, Lra2;

    .line 85
    const/4 v2, 0x0

    .line 86
    invoke-direct {v0, v2, v2, v1, p0}, Lra2;-><init>(FFFF)V

    .line 89
    return-object v0

    .line 90
    :cond_59
    :goto_59
    new-instance p0, Lra2;

    .line 92
    invoke-direct {p0, v2, v2, v2, v2}, Lra2;-><init>(FFFF)V

    .line 95
    return-object p0
.end method

.method public g(I)Landroid/graphics/drawable/Drawable;
    .registers 4

    .line 1
    iget-object v0, p0, Lao1;->g:Ljava/lang/Object;

    .line 3
    check-cast v0, Landroid/content/res/TypedArray;

    .line 5
    invoke-virtual {v0, p1}, Landroid/content/res/TypedArray;->hasValue(I)Z

    .line 8
    move-result v1

    .line 9
    if-eqz v1, :cond_1a

    .line 11
    const/4 v1, 0x0

    .line 12
    invoke-virtual {v0, p1, v1}, Landroid/content/res/TypedArray;->getResourceId(II)I

    .line 15
    move-result v1

    .line 16
    if-eqz v1, :cond_1a

    .line 18
    iget-object p0, p0, Lao1;->d:Ljava/lang/Object;

    .line 20
    check-cast p0, Landroid/content/Context;

    .line 22
    invoke-static {p0, v1}, Le14;->j(Landroid/content/Context;I)Landroid/graphics/drawable/Drawable;

    .line 25
    move-result-object p0

    .line 26
    return-object p0

    .line 27
    :cond_1a
    invoke-virtual {v0, p1}, Landroid/content/res/TypedArray;->getDrawable(I)Landroid/graphics/drawable/Drawable;

    .line 30
    move-result-object p0

    .line 31
    return-object p0
.end method

.method public h(I)Landroid/graphics/drawable/Drawable;
    .registers 5

    .line 1
    iget-object v0, p0, Lao1;->g:Ljava/lang/Object;

    .line 3
    check-cast v0, Landroid/content/res/TypedArray;

    .line 5
    invoke-virtual {v0, p1}, Landroid/content/res/TypedArray;->hasValue(I)Z

    .line 8
    move-result v0

    .line 9
    if-eqz v0, :cond_2a

    .line 11
    iget-object v0, p0, Lao1;->g:Ljava/lang/Object;

    .line 13
    check-cast v0, Landroid/content/res/TypedArray;

    .line 15
    const/4 v1, 0x0

    .line 16
    invoke-virtual {v0, p1, v1}, Landroid/content/res/TypedArray;->getResourceId(II)I

    .line 19
    move-result p1

    .line 20
    if-eqz p1, :cond_2a

    .line 22
    invoke-static {}, Lq9;->a()Lq9;

    .line 25
    move-result-object v0

    .line 26
    iget-object p0, p0, Lao1;->d:Ljava/lang/Object;

    .line 28
    check-cast p0, Landroid/content/Context;

    .line 30
    monitor-enter v0

    .line 31
    :try_start_1e
    iget-object v1, v0, Lq9;->a:Lu72;

    .line 33
    const/4 v2, 0x1

    .line 34
    invoke-virtual {v1, p0, p1, v2}, Lu72;->e(Landroid/content/Context;IZ)Landroid/graphics/drawable/Drawable;

    .line 37
    move-result-object p0
    :try_end_25
    .catchall {:try_start_1e .. :try_end_25} :catchall_27

    .line 38
    monitor-exit v0

    .line 39
    return-object p0

    .line 40
    :catchall_27
    move-exception p0

    .line 41
    :try_start_28
    monitor-exit v0
    :try_end_29
    .catchall {:try_start_28 .. :try_end_29} :catchall_27

    .line 42
    throw p0

    .line 43
    :cond_2a
    const/4 p0, 0x0

    .line 44
    return-object p0
.end method

.method public j(IILra;)Landroid/graphics/Typeface;
    .registers 13

    .line 1
    iget-object v0, p0, Lao1;->g:Ljava/lang/Object;

    .line 3
    check-cast v0, Landroid/content/res/TypedArray;

    .line 5
    const/4 v1, 0x0

    .line 6
    invoke-virtual {v0, p1, v1}, Landroid/content/res/TypedArray;->getResourceId(II)I

    .line 9
    move-result v3

    .line 10
    if-nez v3, :cond_c

    .line 12
    goto :goto_2b

    .line 13
    :cond_c
    iget-object p1, p0, Lao1;->r:Ljava/lang/Object;

    .line 15
    check-cast p1, Landroid/util/TypedValue;

    .line 17
    if-nez p1, :cond_19

    .line 19
    new-instance p1, Landroid/util/TypedValue;

    .line 21
    invoke-direct {p1}, Landroid/util/TypedValue;-><init>()V

    .line 24
    iput-object p1, p0, Lao1;->r:Ljava/lang/Object;

    .line 26
    :cond_19
    iget-object p1, p0, Lao1;->d:Ljava/lang/Object;

    .line 28
    move-object v2, p1

    .line 29
    check-cast v2, Landroid/content/Context;

    .line 31
    iget-object p0, p0, Lao1;->r:Ljava/lang/Object;

    .line 33
    move-object v4, p0

    .line 34
    check-cast v4, Landroid/util/TypedValue;

    .line 36
    sget-object p0, Ly72;->a:Ljava/lang/ThreadLocal;

    .line 38
    invoke-virtual {v2}, Landroid/content/Context;->isRestricted()Z

    .line 41
    move-result p0

    .line 42
    if-eqz p0, :cond_2d

    .line 44
    :goto_2b
    const/4 p0, 0x0

    .line 45
    return-object p0

    .line 46
    :cond_2d
    const/4 v7, 0x1

    .line 47
    const/4 v8, 0x0

    .line 48
    move v5, p2

    .line 49
    move-object v6, p3

    .line 50
    invoke-static/range {v2 .. v8}, Ly72;->b(Landroid/content/Context;ILandroid/util/TypedValue;ILoc4;ZZ)Landroid/graphics/Typeface;

    .line 53
    move-result-object p0

    .line 54
    return-object p0
.end method

.method public n(Lm31;Lkn2;)Lmu1;
    .registers 19

    .line 1
    move-object/from16 v0, p0

    .line 3
    move-object/from16 v1, p1

    .line 5
    move-object/from16 v3, p2

    .line 7
    iget-object v2, v1, Lm31;->i:Ljava/util/List;

    .line 9
    invoke-interface {v2}, Ljava/util/List;->isEmpty()Z

    .line 12
    move-result v2

    .line 13
    if-nez v2, :cond_18

    .line 15
    sget-object v2, Lm;->a:[Landroid/graphics/Bitmap$Config;

    .line 17
    iget-object v4, v1, Lm31;->f:Landroid/graphics/Bitmap$Config;

    .line 19
    invoke-static {v4, v2}, Lve;->N(Ljava/lang/Object;[Ljava/lang/Object;)Z

    .line 22
    move-result v2

    .line 23
    if-eqz v2, :cond_36

    .line 25
    :cond_18
    iget-object v2, v1, Lm31;->f:Landroid/graphics/Bitmap$Config;

    .line 27
    invoke-static {v2}, Lb51;->k(Landroid/graphics/Bitmap$Config;)Z

    .line 30
    move-result v2

    .line 31
    if-nez v2, :cond_21

    .line 33
    goto :goto_33

    .line 34
    :cond_21
    iget-object v2, v1, Lm31;->f:Landroid/graphics/Bitmap$Config;

    .line 36
    invoke-static {v1, v2}, Lao1;->l(Lm31;Landroid/graphics/Bitmap$Config;)Z

    .line 39
    move-result v2

    .line 40
    if-eqz v2, :cond_36

    .line 42
    iget-object v2, v0, Lao1;->r:Ljava/lang/Object;

    .line 44
    check-cast v2, Ldz0;

    .line 46
    invoke-interface {v2, v3}, Ldz0;->a(Lkn2;)Z

    .line 49
    move-result v2

    .line 50
    if-eqz v2, :cond_36

    .line 52
    :goto_33
    iget-object v2, v1, Lm31;->f:Landroid/graphics/Bitmap$Config;

    .line 54
    goto :goto_38

    .line 55
    :cond_36
    sget-object v2, Landroid/graphics/Bitmap$Config;->ARGB_8888:Landroid/graphics/Bitmap$Config;

    .line 57
    :goto_38
    iget-object v0, v0, Lao1;->g:Ljava/lang/Object;

    .line 59
    check-cast v0, Lyt2;

    .line 61
    iget-boolean v0, v0, Lyt2;->r:Z

    .line 63
    if-eqz v0, :cond_44

    .line 65
    iget-object v0, v1, Lm31;->s:Ldr;

    .line 67
    :goto_42
    move-object v14, v0

    .line 68
    goto :goto_47

    .line 69
    :cond_44
    sget-object v0, Ldr;->DISABLED:Ldr;

    .line 71
    goto :goto_42

    .line 72
    :goto_47
    iget-object v0, v3, Lkn2;->a:Lx40;

    .line 74
    sget-object v4, Lgd0;->m:Lgd0;

    .line 76
    invoke-virtual {v0, v4}, Ljava/lang/Object;->equals(Ljava/lang/Object;)Z

    .line 79
    move-result v0

    .line 80
    if-nez v0, :cond_5e

    .line 82
    iget-object v0, v3, Lkn2;->b:Lx40;

    .line 84
    invoke-virtual {v0, v4}, Ljava/lang/Object;->equals(Ljava/lang/Object;)Z

    .line 87
    move-result v0

    .line 88
    if-eqz v0, :cond_5a

    .line 90
    goto :goto_5e

    .line 91
    :cond_5a
    iget-object v0, v1, Lm31;->z:Lue2;

    .line 93
    :goto_5c
    move-object v4, v0

    .line 94
    goto :goto_61

    .line 95
    :cond_5e
    :goto_5e
    sget-object v0, Lue2;->FIT:Lue2;

    .line 97
    goto :goto_5c

    .line 98
    :goto_61
    iget-boolean v0, v1, Lm31;->o:Z

    .line 100
    if-eqz v0, :cond_74

    .line 102
    iget-object v0, v1, Lm31;->i:Ljava/util/List;

    .line 104
    invoke-interface {v0}, Ljava/util/List;->isEmpty()Z

    .line 107
    move-result v0

    .line 108
    if-eqz v0, :cond_74

    .line 110
    sget-object v0, Landroid/graphics/Bitmap$Config;->ALPHA_8:Landroid/graphics/Bitmap$Config;

    .line 112
    if-eq v2, v0, :cond_74

    .line 114
    const/4 v0, 0x1

    .line 115
    :goto_72
    move v6, v0

    .line 116
    goto :goto_76

    .line 117
    :cond_74
    const/4 v0, 0x0

    .line 118
    goto :goto_72

    .line 119
    :goto_76
    new-instance v0, Lmu1;

    .line 121
    iget-object v5, v1, Lm31;->a:Landroid/content/Context;

    .line 123
    move-object v7, v5

    .line 124
    invoke-static {v1}, Lj;->a(Lm31;)Z

    .line 127
    move-result v5

    .line 128
    move-object v8, v7

    .line 129
    iget-boolean v7, v1, Lm31;->p:Z

    .line 131
    move-object v9, v8

    .line 132
    iget-object v8, v1, Lm31;->e:Ljava/lang/String;

    .line 134
    move-object v10, v9

    .line 135
    iget-object v9, v1, Lm31;->k:Lnz0;

    .line 137
    move-object v11, v10

    .line 138
    iget-object v10, v1, Lm31;->l:Luu2;

    .line 140
    move-object v12, v11

    .line 141
    iget-object v11, v1, Lm31;->A:Lmv1;

    .line 143
    move-object v13, v12

    .line 144
    iget-object v12, v1, Lm31;->q:Ldr;

    .line 146
    iget-object v1, v1, Lm31;->r:Ldr;

    .line 148
    move-object v15, v13

    .line 149
    move-object v13, v1

    .line 150
    move-object v1, v15

    .line 151
    invoke-direct/range {v0 .. v14}, Lmu1;-><init>(Landroid/content/Context;Landroid/graphics/Bitmap$Config;Lkn2;Lue2;ZZZLjava/lang/String;Lnz0;Luu2;Lmv1;Ldr;Ldr;Ldr;)V

    .line 154
    return-object v0
.end method

.method public o(Lqb1;)V
    .registers 4

    .line 1
    iget-object v0, p0, Lao1;->r:Ljava/lang/Object;

    .line 3
    check-cast v0, Lx42;

    .line 5
    if-eqz v0, :cond_9

    .line 7
    invoke-virtual {v0}, Lx42;->run()V

    .line 10
    :cond_9
    new-instance v0, Lx42;

    .line 12
    iget-object v1, p0, Lao1;->d:Ljava/lang/Object;

    .line 14
    check-cast v1, Ldc1;

    .line 16
    invoke-direct {v0, v1, p1}, Lx42;-><init>(Ldc1;Lqb1;)V

    .line 19
    iput-object v0, p0, Lao1;->r:Ljava/lang/Object;

    .line 21
    iget-object p0, p0, Lao1;->g:Ljava/lang/Object;

    .line 23
    check-cast p0, Landroid/os/Handler;

    .line 25
    invoke-virtual {p0, v0}, Landroid/os/Handler;->postAtFrontOfQueue(Ljava/lang/Runnable;)Z

    .line 28
    return-void
.end method

.method public onAdClicked()V
    .registers 2

    .line 1
    const-string v0, "Custom event adapter called onAdClicked."

    .line 3
    invoke-static {v0}, Lcom/google/android/gms/ads/internal/util/client/zzo;->zzd(Ljava/lang/String;)V

    .line 6
    iget-object v0, p0, Lao1;->g:Ljava/lang/Object;

    .line 8
    check-cast v0, Lcom/google/android/gms/ads/mediation/MediationInterstitialListener;

    .line 10
    iget-object p0, p0, Lao1;->d:Ljava/lang/Object;

    .line 12
    check-cast p0, Lcom/google/android/gms/ads/mediation/customevent/CustomEventAdapter;

    .line 14
    invoke-interface {v0, p0}, Lcom/google/android/gms/ads/mediation/MediationInterstitialListener;->onAdClicked(Lcom/google/android/gms/ads/mediation/MediationInterstitialAdapter;)V

    .line 17
    return-void
.end method

.method public onAdClosed()V
    .registers 2

    .line 1
    const-string v0, "Custom event adapter called onAdClosed."

    .line 3
    invoke-static {v0}, Lcom/google/android/gms/ads/internal/util/client/zzo;->zzd(Ljava/lang/String;)V

    .line 6
    iget-object v0, p0, Lao1;->g:Ljava/lang/Object;

    .line 8
    check-cast v0, Lcom/google/android/gms/ads/mediation/MediationInterstitialListener;

    .line 10
    iget-object p0, p0, Lao1;->d:Ljava/lang/Object;

    .line 12
    check-cast p0, Lcom/google/android/gms/ads/mediation/customevent/CustomEventAdapter;

    .line 14
    invoke-interface {v0, p0}, Lcom/google/android/gms/ads/mediation/MediationInterstitialListener;->onAdClosed(Lcom/google/android/gms/ads/mediation/MediationInterstitialAdapter;)V

    .line 17
    return-void
.end method

.method public onAdFailedToLoad(I)V
    .registers 3

    .line 1
    const-string v0, "Custom event adapter called onFailedToReceiveAd."

    .line 3
    invoke-static {v0}, Lcom/google/android/gms/ads/internal/util/client/zzo;->zzd(Ljava/lang/String;)V

    .line 6
    iget-object v0, p0, Lao1;->g:Ljava/lang/Object;

    .line 8
    check-cast v0, Lcom/google/android/gms/ads/mediation/MediationInterstitialListener;

    .line 10
    iget-object p0, p0, Lao1;->d:Ljava/lang/Object;

    .line 12
    check-cast p0, Lcom/google/android/gms/ads/mediation/customevent/CustomEventAdapter;

    .line 14
    invoke-interface {v0, p0, p1}, Lcom/google/android/gms/ads/mediation/MediationInterstitialListener;->onAdFailedToLoad(Lcom/google/android/gms/ads/mediation/MediationInterstitialAdapter;I)V

    .line 17
    return-void
.end method

.method public onAdFailedToLoad(Lcom/google/android/gms/ads/AdError;)V
    .registers 3

    .line 18
    const-string v0, "Custom event adapter called onFailedToReceiveAd."

    invoke-static {v0}, Lcom/google/android/gms/ads/internal/util/client/zzo;->zzd(Ljava/lang/String;)V

    iget-object v0, p0, Lao1;->g:Ljava/lang/Object;

    check-cast v0, Lcom/google/android/gms/ads/mediation/MediationInterstitialListener;

    iget-object p0, p0, Lao1;->d:Ljava/lang/Object;

    check-cast p0, Lcom/google/android/gms/ads/mediation/customevent/CustomEventAdapter;

    .line 19
    invoke-interface {v0, p0, p1}, Lcom/google/android/gms/ads/mediation/MediationInterstitialListener;->onAdFailedToLoad(Lcom/google/android/gms/ads/mediation/MediationInterstitialAdapter;Lcom/google/android/gms/ads/AdError;)V

    return-void
.end method

.method public onAdLeftApplication()V
    .registers 2

    .line 1
    const-string v0, "Custom event adapter called onAdLeftApplication."

    .line 3
    invoke-static {v0}, Lcom/google/android/gms/ads/internal/util/client/zzo;->zzd(Ljava/lang/String;)V

    .line 6
    iget-object v0, p0, Lao1;->g:Ljava/lang/Object;

    .line 8
    check-cast v0, Lcom/google/android/gms/ads/mediation/MediationInterstitialListener;

    .line 10
    iget-object p0, p0, Lao1;->d:Ljava/lang/Object;

    .line 12
    check-cast p0, Lcom/google/android/gms/ads/mediation/customevent/CustomEventAdapter;

    .line 14
    invoke-interface {v0, p0}, Lcom/google/android/gms/ads/mediation/MediationInterstitialListener;->onAdLeftApplication(Lcom/google/android/gms/ads/mediation/MediationInterstitialAdapter;)V

    .line 17
    return-void
.end method

.method public onAdLoaded()V
    .registers 2

    .line 1
    const-string v0, "Custom event adapter called onReceivedAd."

    .line 3
    invoke-static {v0}, Lcom/google/android/gms/ads/internal/util/client/zzo;->zzd(Ljava/lang/String;)V

    .line 6
    iget-object v0, p0, Lao1;->g:Ljava/lang/Object;

    .line 8
    check-cast v0, Lcom/google/android/gms/ads/mediation/MediationInterstitialListener;

    .line 10
    iget-object p0, p0, Lao1;->r:Ljava/lang/Object;

    .line 12
    check-cast p0, Lcom/google/android/gms/ads/mediation/customevent/CustomEventAdapter;

    .line 14
    invoke-interface {v0, p0}, Lcom/google/android/gms/ads/mediation/MediationInterstitialListener;->onAdLoaded(Lcom/google/android/gms/ads/mediation/MediationInterstitialAdapter;)V

    .line 17
    return-void
.end method

.method public onAdOpened()V
    .registers 2

    .line 1
    const-string v0, "Custom event adapter called onAdOpened."

    .line 3
    invoke-static {v0}, Lcom/google/android/gms/ads/internal/util/client/zzo;->zzd(Ljava/lang/String;)V

    .line 6
    iget-object v0, p0, Lao1;->g:Ljava/lang/Object;

    .line 8
    check-cast v0, Lcom/google/android/gms/ads/mediation/MediationInterstitialListener;

    .line 10
    iget-object p0, p0, Lao1;->d:Ljava/lang/Object;

    .line 12
    check-cast p0, Lcom/google/android/gms/ads/mediation/customevent/CustomEventAdapter;

    .line 14
    invoke-interface {v0, p0}, Lcom/google/android/gms/ads/mediation/MediationInterstitialListener;->onAdOpened(Lcom/google/android/gms/ads/mediation/MediationInterstitialAdapter;)V

    .line 17
    return-void
.end method

.method public synthetic onComplete(Lcom/google/android/gms/tasks/Task;)V
    .registers 3

    .line 1
    iget-object p1, p0, Lao1;->d:Ljava/lang/Object;

    .line 3
    check-cast p1, Lw92;

    .line 5
    iget-object v0, p0, Lao1;->g:Ljava/lang/Object;

    .line 7
    check-cast v0, Ljava/lang/String;

    .line 9
    iget-object p0, p0, Lao1;->r:Ljava/lang/Object;

    .line 11
    check-cast p0, Ljava/util/concurrent/ScheduledFuture;

    .line 13
    iget-object p1, p1, Lw92;->a:Lan2;

    .line 15
    monitor-enter p1

    .line 16
    :try_start_f
    invoke-virtual {p1, v0}, Lan2;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    .line 19
    monitor-exit p1
    :try_end_13
    .catchall {:try_start_f .. :try_end_13} :catchall_18

    .line 20
    const/4 p1, 0x0

    .line 21
    invoke-interface {p0, p1}, Ljava/util/concurrent/Future;->cancel(Z)Z

    .line 24
    return-void

    .line 25
    :catchall_18
    move-exception p0

    .line 26
    :try_start_19
    monitor-exit p1
    :try_end_1a
    .catchall {:try_start_19 .. :try_end_1a} :catchall_18

    .line 27
    throw p0
.end method

.method public p()V
    .registers 1

    .line 1
    iget-object p0, p0, Lao1;->g:Ljava/lang/Object;

    .line 3
    check-cast p0, Landroid/content/res/TypedArray;

    .line 5
    invoke-virtual {p0}, Landroid/content/res/TypedArray;->recycle()V

    .line 8
    return-void
.end method

.method public q(Ljava/lang/String;)Lic2;
    .registers 6

    .line 1
    const/4 v0, 0x0

    .line 2
    if-nez p1, :cond_5

    .line 4
    goto/16 :goto_98

    .line 6
    :cond_5
    const-string v1, "\""

    .line 8
    invoke-virtual {p1, v1}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    .line 11
    move-result v2

    .line 12
    const/4 v3, 0x1

    .line 13
    if-eqz v2, :cond_24

    .line 15
    invoke-virtual {p1, v1}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    .line 18
    move-result v2

    .line 19
    if-eqz v2, :cond_24

    .line 21
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    .line 24
    move-result v2

    .line 25
    sub-int/2addr v2, v3

    .line 26
    invoke-virtual {p1, v3, v2}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    .line 29
    move-result-object p1

    .line 30
    const-string v2, "\\\""

    .line 32
    invoke-virtual {p1, v2, v1}, Ljava/lang/String;->replace(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Ljava/lang/String;

    .line 35
    move-result-object p1

    .line 36
    goto :goto_41

    .line 37
    :cond_24
    const-string v1, "\'"

    .line 39
    invoke-virtual {p1, v1}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    .line 42
    move-result v2

    .line 43
    if-eqz v2, :cond_41

    .line 45
    invoke-virtual {p1, v1}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    .line 48
    move-result v2

    .line 49
    if-eqz v2, :cond_41

    .line 51
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    .line 54
    move-result v2

    .line 55
    sub-int/2addr v2, v3

    .line 56
    invoke-virtual {p1, v3, v2}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    .line 59
    move-result-object p1

    .line 60
    const-string v2, "\\\'"

    .line 62
    invoke-virtual {p1, v2, v1}, Ljava/lang/String;->replace(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Ljava/lang/String;

    .line 65
    move-result-object p1

    .line 66
    :cond_41
    :goto_41
    const-string v1, "\\\n"

    .line 68
    const-string v2, ""

    .line 70
    invoke-virtual {p1, v1, v2}, Ljava/lang/String;->replace(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Ljava/lang/String;

    .line 73
    move-result-object p1

    .line 74
    const-string v1, "\\A"

    .line 76
    const-string v2, "\n"

    .line 78
    invoke-virtual {p1, v1, v2}, Ljava/lang/String;->replace(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Ljava/lang/String;

    .line 81
    move-result-object p1

    .line 82
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    .line 85
    move-result v1

    .line 86
    if-le v1, v3, :cond_98

    .line 88
    const-string v1, "#"

    .line 90
    invoke-virtual {p1, v1}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    .line 93
    move-result v1

    .line 94
    if-eqz v1, :cond_98

    .line 96
    invoke-virtual {p1, v3}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    .line 99
    move-result-object p1

    .line 100
    iget-object v1, p0, Lao1;->r:Ljava/lang/Object;

    .line 102
    check-cast v1, Ljava/util/HashMap;

    .line 104
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    .line 107
    move-result v2

    .line 108
    if-nez v2, :cond_6e

    .line 110
    return-object v0

    .line 111
    :cond_6e
    iget-object v0, p0, Lao1;->d:Ljava/lang/Object;

    .line 113
    check-cast v0, Ldc2;

    .line 115
    iget-object v0, v0, Lic2;->c:Ljava/lang/String;

    .line 117
    invoke-virtual {p1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    .line 120
    move-result v0

    .line 121
    if-eqz v0, :cond_7f

    .line 123
    iget-object p0, p0, Lao1;->d:Ljava/lang/Object;

    .line 125
    check-cast p0, Ldc2;

    .line 127
    return-object p0

    .line 128
    :cond_7f
    invoke-virtual {v1, p1}, Ljava/util/HashMap;->containsKey(Ljava/lang/Object;)Z

    .line 131
    move-result v0

    .line 132
    if-eqz v0, :cond_8c

    .line 134
    invoke-virtual {v1, p1}, Ljava/util/HashMap;->get(Ljava/lang/Object;)Ljava/lang/Object;

    .line 137
    move-result-object p0

    .line 138
    check-cast p0, Lic2;

    .line 140
    return-object p0

    .line 141
    :cond_8c
    iget-object p0, p0, Lao1;->d:Ljava/lang/Object;

    .line 143
    check-cast p0, Ldc2;

    .line 145
    invoke-static {p0, p1}, Lao1;->i(Lgc2;Ljava/lang/String;)Lic2;

    .line 148
    move-result-object p0

    .line 149
    invoke-virtual {v1, p1, p0}, Ljava/util/HashMap;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 152
    return-object p0

    .line 153
    :cond_98
    :goto_98
    return-object v0
.end method

.method public r()Ljava/io/File;
    .registers 6

    .line 1
    iget-object v0, p0, Lao1;->g:Ljava/lang/Object;

    .line 3
    check-cast v0, Lks2;

    .line 5
    new-instance v1, Ljava/io/File;

    .line 7
    invoke-interface {v0}, Lks2;->get()Ljava/lang/Object;

    .line 10
    move-result-object v0

    .line 11
    check-cast v0, Ljava/lang/String;

    .line 13
    iget-object p0, p0, Lao1;->r:Ljava/lang/Object;

    .line 15
    check-cast p0, Lks2;

    .line 17
    invoke-interface {p0}, Lks2;->get()Ljava/lang/Object;

    .line 20
    move-result-object p0

    .line 21
    check-cast p0, Ljava/lang/String;

    .line 23
    invoke-static {v0}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    .line 26
    move-result-object v2

    .line 27
    invoke-virtual {v2}, Ljava/lang/String;->length()I

    .line 30
    move-result v2

    .line 31
    invoke-static {p0}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    .line 34
    move-result-object v3

    .line 35
    invoke-virtual {v3}, Ljava/lang/String;->length()I

    .line 38
    move-result v3

    .line 39
    add-int/lit8 v2, v2, 0x1

    .line 41
    add-int/2addr v2, v3

    .line 42
    new-instance v3, Ljava/lang/StringBuilder;

    .line 44
    add-int/lit8 v2, v2, 0x3

    .line 46
    invoke-direct {v3, v2}, Ljava/lang/StringBuilder;-><init>(I)V

    .line 49
    const-string v2, "/"

    .line 51
    const-string v4, ".pb"

    .line 53
    invoke-static {v3, v0, v2, p0, v4}, Ld30;->q(Ljava/lang/StringBuilder;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    .line 56
    move-result-object p0

    .line 57
    invoke-direct {v1, p0}, Ljava/io/File;-><init>(Ljava/lang/String;)V

    .line 60
    return-object v1
.end method

.method public s(Ldg3;Ljava/util/Set;Ljava/lang/String;)V
    .registers 13

    .line 1
    invoke-interface {p2}, Ljava/util/Set;->isEmpty()Z

    .line 4
    move-result v0

    .line 5
    const/4 v1, 0x1

    .line 6
    const/4 v2, 0x0

    .line 7
    if-nez v0, :cond_3b

    .line 9
    iget-object v0, p0, Lao1;->d:Ljava/lang/Object;

    .line 11
    check-cast v0, Ljava/util/concurrent/atomic/AtomicBoolean;

    .line 13
    invoke-virtual {v0, v1}, Ljava/util/concurrent/atomic/AtomicBoolean;->getAndSet(Z)Z

    .line 16
    move-result v0

    .line 17
    if-nez v0, :cond_3b

    .line 19
    sget-object v0, Lln3;->g:Lln3;

    .line 21
    if-nez v0, :cond_2b

    .line 23
    const-class v0, Lln3;

    .line 25
    monitor-enter v0

    .line 26
    :try_start_19
    sget-object v3, Lln3;->g:Lln3;

    .line 28
    if-nez v3, :cond_27

    .line 30
    new-instance v3, Lln3;

    .line 32
    invoke-direct {v3, v2}, Lln3;-><init>(I)V

    .line 35
    sput-object v3, Lln3;->g:Lln3;

    .line 37
    goto :goto_27

    .line 38
    :catchall_25
    move-exception p0

    .line 39
    goto :goto_29

    .line 40
    :cond_27
    :goto_27
    monitor-exit v0

    .line 41
    goto :goto_2b

    .line 42
    :goto_29
    monitor-exit v0
    :try_end_2a
    .catchall {:try_start_19 .. :try_end_2a} :catchall_25

    .line 43
    throw p0

    .line 44
    :cond_2b
    :goto_2b
    sget-object v0, Lln3;->g:Lln3;

    .line 46
    new-instance v3, Liq3;

    .line 48
    const/16 v4, 0xd

    .line 50
    invoke-direct {v3, v4}, Liq3;-><init>(I)V

    .line 53
    iget-object v0, v0, Lln3;->d:Ljava/lang/Object;

    .line 55
    check-cast v0, Ljava/util/concurrent/CopyOnWriteArrayList;

    .line 57
    invoke-virtual {v0, v2, v3}, Ljava/util/concurrent/CopyOnWriteArrayList;->add(ILjava/lang/Object;)V

    .line 60
    :cond_3b
    invoke-virtual {p1}, Ldg3;->i()[B

    .line 63
    move-result-object p1

    .line 64
    iget-object v0, p0, Lao1;->g:Ljava/lang/Object;

    .line 66
    check-cast v0, Ljava/util/concurrent/ConcurrentHashMap;

    .line 68
    new-instance v3, Lr54;

    .line 70
    invoke-direct {v3, p1}, Lr54;-><init>([B)V

    .line 73
    invoke-virtual {v0, p3, v3}, Ljava/util/concurrent/ConcurrentHashMap;->compute(Ljava/lang/Object;Ljava/util/function/BiFunction;)Ljava/lang/Object;

    .line 76
    invoke-interface {p2}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    .line 79
    move-result-object p2

    .line 80
    :cond_4f
    :goto_4f
    invoke-interface {p2}, Ljava/util/Iterator;->hasNext()Z

    .line 83
    move-result v0

    .line 84
    if-eqz v0, :cond_e3

    .line 86
    invoke-interface {p2}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    .line 89
    move-result-object v0

    .line 90
    check-cast v0, Ljava/lang/String;

    .line 92
    iget-object v3, p0, Lao1;->r:Ljava/lang/Object;

    .line 94
    check-cast v3, Ljava/util/concurrent/ConcurrentHashMap;

    .line 96
    new-instance v4, Ljava/util/concurrent/atomic/AtomicReference;

    .line 98
    new-instance v5, Ls54;

    .line 100
    invoke-direct {v5, p3, p1}, Ls54;-><init>(Ljava/lang/String;[B)V

    .line 103
    invoke-direct {v4, v5}, Ljava/util/concurrent/atomic/AtomicReference;-><init>(Ljava/lang/Object;)V

    .line 106
    invoke-virtual {v3, v0, v4}, Ljava/util/concurrent/ConcurrentHashMap;->putIfAbsent(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 109
    move-result-object v0

    .line 110
    check-cast v0, Ljava/util/concurrent/atomic/AtomicReference;

    .line 112
    if-eqz v0, :cond_4f

    .line 114
    :goto_71
    invoke-virtual {v0}, Ljava/util/concurrent/atomic/AtomicReference;->get()Ljava/lang/Object;

    .line 117
    move-result-object v3

    .line 118
    instance-of v4, v3, Ls54;

    .line 120
    if-eqz v4, :cond_a4

    .line 122
    move-object v4, v3

    .line 123
    check-cast v4, Ls54;

    .line 125
    iget-object v5, v4, Ls54;->a:Ljava/lang/String;

    .line 127
    invoke-virtual {p3, v5}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    .line 130
    move-result v5

    .line 131
    if-eqz v5, :cond_88

    .line 133
    invoke-virtual {v4, p1}, Ls54;->a([B)V

    .line 136
    goto :goto_4f

    .line 137
    :cond_88
    new-instance v5, Ls54;

    .line 139
    invoke-direct {v5, p3, p1}, Ls54;-><init>(Ljava/lang/String;[B)V

    .line 142
    iget-object v6, v4, Ls54;->a:Ljava/lang/String;

    .line 144
    invoke-virtual {p3, v6}, Ljava/lang/String;->compareTo(Ljava/lang/String;)I

    .line 147
    move-result v6

    .line 148
    const/4 v7, 0x2

    .line 149
    if-gez v6, :cond_9d

    .line 151
    new-array v6, v7, [Ls54;

    .line 153
    aput-object v5, v6, v2

    .line 155
    aput-object v4, v6, v1

    .line 157
    goto :goto_d4

    .line 158
    :cond_9d
    new-array v6, v7, [Ls54;

    .line 160
    aput-object v4, v6, v2

    .line 162
    aput-object v5, v6, v1

    .line 164
    goto :goto_d4

    .line 165
    :cond_a4
    move-object v4, v3

    .line 166
    check-cast v4, [Ls54;

    .line 168
    invoke-static {v4, p3}, Ljava/util/Arrays;->binarySearch([Ljava/lang/Object;Ljava/lang/Object;)I

    .line 171
    move-result v5

    .line 172
    if-ltz v5, :cond_b3

    .line 174
    aget-object v0, v4, v5

    .line 176
    invoke-virtual {v0, p1}, Ls54;->a([B)V

    .line 179
    goto :goto_4f

    .line 180
    :cond_b3
    not-int v5, v5

    .line 181
    array-length v6, v4

    .line 182
    add-int/lit8 v7, v6, 0x1

    .line 184
    sub-int/2addr v6, v5

    .line 185
    if-nez v6, :cond_c2

    .line 187
    invoke-static {v4, v7}, Ljava/util/Arrays;->copyOf([Ljava/lang/Object;I)[Ljava/lang/Object;

    .line 190
    move-result-object v4

    .line 191
    check-cast v4, [Ls54;

    .line 193
    move-object v6, v4

    .line 194
    goto :goto_cd

    .line 195
    :cond_c2
    new-array v7, v7, [Ls54;

    .line 197
    invoke-static {v4, v2, v7, v2, v5}, Ljava/lang/System;->arraycopy(Ljava/lang/Object;ILjava/lang/Object;II)V

    .line 200
    add-int/lit8 v8, v5, 0x1

    .line 202
    invoke-static {v4, v5, v7, v8, v6}, Ljava/lang/System;->arraycopy(Ljava/lang/Object;ILjava/lang/Object;II)V

    .line 205
    move-object v6, v7

    .line 206
    :goto_cd
    new-instance v4, Ls54;

    .line 208
    invoke-direct {v4, p3, p1}, Ls54;-><init>(Ljava/lang/String;[B)V

    .line 211
    aput-object v4, v6, v5

    .line 213
    :cond_d4
    :goto_d4
    invoke-virtual {v0, v3, v6}, Ljava/util/concurrent/atomic/AtomicReference;->compareAndSet(Ljava/lang/Object;Ljava/lang/Object;)Z

    .line 216
    move-result v4

    .line 217
    if-eqz v4, :cond_dc

    .line 219
    goto/16 :goto_4f

    .line 221
    :cond_dc
    invoke-virtual {v0}, Ljava/util/concurrent/atomic/AtomicReference;->get()Ljava/lang/Object;

    .line 224
    move-result-object v4

    .line 225
    if-eq v4, v3, :cond_d4

    .line 227
    goto :goto_71

    .line 228
    :cond_e3
    return-void
.end method

.method public shutdown()V
    .registers 2

    .line 1
    iget-object v0, p0, Lao1;->d:Ljava/lang/Object;

    .line 3
    check-cast v0, Landroid/net/ConnectivityManager;

    .line 5
    iget-object p0, p0, Lao1;->r:Ljava/lang/Object;

    .line 7
    check-cast p0, Lh5;

    .line 9
    invoke-virtual {v0, p0}, Landroid/net/ConnectivityManager;->unregisterNetworkCallback(Landroid/net/ConnectivityManager$NetworkCallback;)V

    .line 12
    return-void
.end method

.method public t()V
    .registers 5

    .line 1
    const-string v0, "HsdpLoadingPanel"

    .line 3
    const-string v1, "try to hideLoading"

    .line 5
    invoke-static {v0, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 8
    iget-object v0, p0, Lao1;->r:Ljava/lang/Object;

    .line 10
    check-cast v0, Landroid/view/View;

    .line 12
    if-nez v0, :cond_e

    .line 14
    return-void

    .line 15
    :cond_e
    iget-object v1, p0, Lao1;->d:Ljava/lang/Object;

    .line 17
    check-cast v1, Landroid/app/Activity;

    .line 19
    new-instance v2, Lzv0;

    .line 21
    const/16 v3, 0x17

    .line 23
    invoke-direct {v2, v3, p0, v0}, Lzv0;-><init>(ILjava/lang/Object;Ljava/lang/Object;)V

    .line 26
    invoke-virtual {v1, v2}, Landroid/app/Activity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 29
    return-void
.end method

.method public declared-synchronized u(JIIJ)V
    .registers 24

    .line 1
    move-object/from16 v1, p0

    .line 3
    monitor-enter p0

    .line 4
    :try_start_3
    iget-object v0, v1, Lao1;->d:Ljava/lang/Object;

    .line 6
    check-cast v0, Ldx3;

    .line 8
    iget-object v0, v0, Ldx3;->z:Lp90;

    .line 10
    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 13
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    .line 16
    move-result-wide v2

    .line 17
    iget-object v0, v1, Lao1;->r:Ljava/lang/Object;

    .line 19
    check-cast v0, Ljava/util/concurrent/atomic/AtomicLong;

    .line 21
    invoke-virtual {v0}, Ljava/util/concurrent/atomic/AtomicLong;->get()J

    .line 24
    move-result-wide v4

    .line 25
    const-wide/16 v6, -0x1

    .line 27
    cmp-long v4, v4, v6

    .line 29
    if-nez v4, :cond_1f

    .line 31
    goto :goto_2e

    .line 32
    :cond_1f
    invoke-virtual {v0}, Ljava/util/concurrent/atomic/AtomicLong;->get()J

    .line 35
    move-result-wide v4
    :try_end_23
    .catchall {:try_start_3 .. :try_end_23} :catchall_62

    .line 36
    sub-long v4, v2, v4

    .line 38
    const-wide/32 v6, 0x1b7740

    .line 41
    cmp-long v0, v4, v6

    .line 43
    if-gtz v0, :cond_2e

    .line 45
    monitor-exit p0

    .line 46
    return-void

    .line 47
    :cond_2e
    :goto_2e
    :try_start_2e
    iget-object v0, v1, Lao1;->g:Ljava/lang/Object;

    .line 49
    check-cast v0, Ljd3;

    .line 51
    new-instance v4, Lcv2;

    .line 53
    new-instance v5, Lan1;

    .line 55
    const/4 v14, 0x0

    .line 56
    const/4 v15, 0x0

    .line 57
    const v6, 0x8dcd

    .line 60
    const/4 v8, 0x0

    .line 61
    const/4 v13, 0x0

    .line 62
    move-wide/from16 v9, p1

    .line 64
    move/from16 v7, p3

    .line 66
    move/from16 v16, p4

    .line 68
    move-wide/from16 v11, p5

    .line 70
    invoke-direct/range {v5 .. v16}, Lan1;-><init>(IIIJJLjava/lang/String;Ljava/lang/String;II)V

    .line 73
    filled-new-array {v5}, [Lan1;

    .line 76
    move-result-object v5

    .line 77
    invoke-static {v5}, Ljava/util/Arrays;->asList([Ljava/lang/Object;)Ljava/util/List;

    .line 80
    move-result-object v5

    .line 81
    const/4 v6, 0x0

    .line 82
    invoke-direct {v4, v6, v5}, Lcv2;-><init>(ILjava/util/List;)V

    .line 85
    invoke-virtual {v0, v4}, Ljd3;->c(Lcv2;)Lcom/google/android/gms/tasks/Task;

    .line 88
    move-result-object v0

    .line 89
    new-instance v4, Lwt;

    .line 91
    invoke-direct {v4, v1, v2, v3}, Lwt;-><init>(Lao1;J)V

    .line 94
    invoke-virtual {v0, v4}, Lcom/google/android/gms/tasks/Task;->addOnFailureListener(Lcom/google/android/gms/tasks/OnFailureListener;)Lcom/google/android/gms/tasks/Task;
    :try_end_60
    .catchall {:try_start_2e .. :try_end_60} :catchall_62

    .line 97
    monitor-exit p0

    .line 98
    return-void

    .line 99
    :catchall_62
    move-exception v0

    .line 100
    :try_start_63
    monitor-exit p0
    :try_end_64
    .catchall {:try_start_63 .. :try_end_64} :catchall_62

    .line 101
    throw v0
.end method

.method public v()Z
    .registers 2

    .line 1
    iget-object p0, p0, Lao1;->d:Ljava/lang/Object;

    .line 3
    check-cast p0, Landroid/app/Activity;

    .line 5
    invoke-virtual {p0}, Landroid/content/Context;->getResources()Landroid/content/res/Resources;

    .line 8
    move-result-object p0

    .line 9
    invoke-virtual {p0}, Landroid/content/res/Resources;->getConfiguration()Landroid/content/res/Configuration;

    .line 12
    move-result-object p0

    .line 13
    iget p0, p0, Landroid/content/res/Configuration;->uiMode:I

    .line 15
    and-int/lit8 p0, p0, 0x30

    .line 17
    const/16 v0, 0x20

    .line 19
    if-ne p0, v0, :cond_16

    .line 21
    const/4 p0, 0x1

    .line 22
    return p0

    .line 23
    :cond_16
    const/4 p0, 0x0

    .line 24
    return p0
.end method

.method public zzb()Ljava/lang/Object;
    .registers 5

    .line 1
    iget-object v0, p0, Lao1;->d:Ljava/lang/Object;

    .line 3
    check-cast v0, Lva4;

    .line 5
    invoke-virtual {v0}, Lva4;->zzb()Ljava/lang/Object;

    .line 8
    move-result-object v0

    .line 9
    check-cast v0, Ljg3;

    .line 11
    iget-object v0, p0, Lao1;->g:Ljava/lang/Object;

    .line 13
    check-cast v0, Lrl3;

    .line 15
    iget-object v0, v0, Lrl3;->d:Ljava/lang/Object;

    .line 17
    check-cast v0, Landroid/app/Application;

    .line 19
    sget-object v1, Lcp3;->b:Ly50;

    .line 21
    invoke-static {v1}, Lle3;->w(Ljava/lang/Object;)V

    .line 24
    iget-object p0, p0, Lao1;->r:Ljava/lang/Object;

    .line 26
    check-cast p0, Lva4;

    .line 28
    invoke-virtual {p0}, Lva4;->zzb()Ljava/lang/Object;

    .line 31
    move-result-object p0

    .line 32
    check-cast p0, Lpo3;

    .line 34
    new-instance v2, Lto3;

    .line 36
    const/4 v3, 0x0

    .line 37
    invoke-direct {v2, v0, v1, p0, v3}, Lto3;-><init>(Landroid/app/Application;Ljava/util/concurrent/Executor;Lpo3;Z)V

    .line 40
    return-object v2
.end method
