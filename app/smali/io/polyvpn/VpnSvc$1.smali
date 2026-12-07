.class Lio/polyvpn/VpnSvc$1;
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

.field final synthetic val$config:Ljava/lang/String;

.field final synthetic val$my:I


# direct methods
.method constructor <init>(Lio/polyvpn/VpnSvc;Ljava/lang/String;I)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 67
    iput-object p1, p0, Lio/polyvpn/VpnSvc$1;->this$0:Lio/polyvpn/VpnSvc;

    iput-object p2, p0, Lio/polyvpn/VpnSvc$1;->val$config:Ljava/lang/String;

    iput p3, p0, Lio/polyvpn/VpnSvc$1;->val$my:I

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 3

    .line 70
    iget-object v0, p0, Lio/polyvpn/VpnSvc$1;->this$0:Lio/polyvpn/VpnSvc;

    iget-object v1, p0, Lio/polyvpn/VpnSvc$1;->val$config:Ljava/lang/String;

    iget v2, p0, Lio/polyvpn/VpnSvc$1;->val$my:I

    invoke-static {v0, v1, v2}, Lio/polyvpn/VpnSvc;->access$000(Lio/polyvpn/VpnSvc;Ljava/lang/String;I)V

    return-void
.end method
