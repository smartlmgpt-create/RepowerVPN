.class Lio/polyvpn/VpnSvc$2;
.super Ljava/lang/Object;
.source "VpnSvc.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lio/polyvpn/VpnSvc;->onStartCommand(Landroid/content/Intent;II)I
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lio/polyvpn/VpnSvc;


# direct methods
.method constructor <init>(Lio/polyvpn/VpnSvc;)V
    .locals 0

    .line 74
    iput-object p1, p0, Lio/polyvpn/VpnSvc$2;->this$0:Lio/polyvpn/VpnSvc;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 1

    .line 77
    iget-object v0, p0, Lio/polyvpn/VpnSvc$2;->this$0:Lio/polyvpn/VpnSvc;

    invoke-static {v0}, Lio/polyvpn/VpnSvc;->access$100(Lio/polyvpn/VpnSvc;)V

    return-void
.end method
