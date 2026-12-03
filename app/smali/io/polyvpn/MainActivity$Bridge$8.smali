.class Lio/polyvpn/MainActivity$Bridge$8;
.super Ljava/lang/Object;
.source "MainActivity.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lio/polyvpn/MainActivity$Bridge;->disconnect()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$1:Lio/polyvpn/MainActivity$Bridge;


# direct methods
.method constructor <init>(Lio/polyvpn/MainActivity$Bridge;)V
    .locals 0

    .line 656
    iput-object p1, p0, Lio/polyvpn/MainActivity$Bridge$8;->this$1:Lio/polyvpn/MainActivity$Bridge;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 3

    .line 659
    new-instance v0, Landroid/content/Intent;

    iget-object v1, p0, Lio/polyvpn/MainActivity$Bridge$8;->this$1:Lio/polyvpn/MainActivity$Bridge;

    iget-object v1, v1, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    const-class v2, Lio/polyvpn/VpnSvc;

    invoke-direct {v0, v1, v2}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V

    .line 660
    const-string v1, "stop"

    invoke-virtual {v0, v1}, Landroid/content/Intent;->setAction(Ljava/lang/String;)Landroid/content/Intent;

    .line 661
    iget-object v1, p0, Lio/polyvpn/MainActivity$Bridge$8;->this$1:Lio/polyvpn/MainActivity$Bridge;

    iget-object v1, v1, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    invoke-virtual {v1, v0}, Lio/polyvpn/MainActivity;->startService(Landroid/content/Intent;)Landroid/content/ComponentName;

    return-void
.end method
