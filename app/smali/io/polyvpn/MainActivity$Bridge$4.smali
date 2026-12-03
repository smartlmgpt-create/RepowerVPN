.class Lio/polyvpn/MainActivity$Bridge$4;
.super Ljava/lang/Object;
.source "MainActivity.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lio/polyvpn/MainActivity$Bridge;->setBars(Ljava/lang/String;Z)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$1:Lio/polyvpn/MainActivity$Bridge;

.field final synthetic val$color:Ljava/lang/String;

.field final synthetic val$light:Z


# direct methods
.method constructor <init>(Lio/polyvpn/MainActivity$Bridge;Ljava/lang/String;Z)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 513
    iput-object p1, p0, Lio/polyvpn/MainActivity$Bridge$4;->this$1:Lio/polyvpn/MainActivity$Bridge;

    iput-object p2, p0, Lio/polyvpn/MainActivity$Bridge$4;->val$color:Ljava/lang/String;

    iput-boolean p3, p0, Lio/polyvpn/MainActivity$Bridge$4;->val$light:Z

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 5

    .line 517
    :try_start_0
    iget-object v0, p0, Lio/polyvpn/MainActivity$Bridge$4;->val$color:Ljava/lang/String;

    invoke-static {v0}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v0

    .line 518
    iget-object v1, p0, Lio/polyvpn/MainActivity$Bridge$4;->this$1:Lio/polyvpn/MainActivity$Bridge;

    iget-object v1, v1, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    invoke-virtual {v1}, Lio/polyvpn/MainActivity;->getWindow()Landroid/view/Window;

    move-result-object v1

    .line 519
    sget v2, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v3, 0x17

    const/16 v4, 0x15

    if-lt v2, v4, :cond_1

    sget v2, Landroid/os/Build$VERSION;->SDK_INT:I

    if-ge v2, v3, :cond_0

    iget-boolean v2, p0, Lio/polyvpn/MainActivity$Bridge$4;->val$light:Z

    if-nez v2, :cond_1

    :cond_0
    invoke-virtual {v1, v0}, Landroid/view/Window;->setStatusBarColor(I)V

    .line 520
    :cond_1
    sget v2, Landroid/os/Build$VERSION;->SDK_INT:I

    if-lt v2, v4, :cond_3

    sget v2, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v4, 0x1a

    if-ge v2, v4, :cond_2

    iget-boolean v2, p0, Lio/polyvpn/MainActivity$Bridge$4;->val$light:Z

    if-nez v2, :cond_3

    :cond_2
    invoke-virtual {v1, v0}, Landroid/view/Window;->setNavigationBarColor(I)V

    .line 521
    :cond_3
    iget-object v2, p0, Lio/polyvpn/MainActivity$Bridge$4;->this$1:Lio/polyvpn/MainActivity$Bridge;

    iget-object v2, v2, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    invoke-static {v2}, Lio/polyvpn/MainActivity;->access$300(Lio/polyvpn/MainActivity;)Landroid/webkit/WebView;

    move-result-object v2

    invoke-virtual {v2, v0}, Landroid/webkit/WebView;->setBackgroundColor(I)V

    .line 522
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    if-lt v0, v3, :cond_5

    .line 523
    invoke-virtual {v1}, Landroid/view/Window;->getDecorView()Landroid/view/View;

    move-result-object v0

    invoke-virtual {v0}, Landroid/view/View;->getSystemUiVisibility()I

    move-result v0

    .line 524
    iget-boolean v2, p0, Lio/polyvpn/MainActivity$Bridge$4;->val$light:Z

    if-eqz v2, :cond_4

    or-int/lit16 v0, v0, 0x2000

    goto :goto_0

    :cond_4
    and-int/lit16 v0, v0, -0x2001

    .line 525
    :goto_0
    invoke-virtual {v1}, Landroid/view/Window;->getDecorView()Landroid/view/View;

    move-result-object v1

    invoke-virtual {v1, v0}, Landroid/view/View;->setSystemUiVisibility(I)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    :catch_0
    :cond_5
    return-void
.end method
