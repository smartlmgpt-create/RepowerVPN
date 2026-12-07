.class Lio/polyvpn/MainActivity$Bridge$9;
.super Ljava/lang/Object;
.source "MainActivity.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lio/polyvpn/MainActivity$Bridge;->openUrl(Ljava/lang/String;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$1:Lio/polyvpn/MainActivity$Bridge;

.field final synthetic val$url:Ljava/lang/String;


# direct methods
.method constructor <init>(Lio/polyvpn/MainActivity$Bridge;Ljava/lang/String;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 668
    iput-object p1, p0, Lio/polyvpn/MainActivity$Bridge$9;->this$1:Lio/polyvpn/MainActivity$Bridge;

    iput-object p2, p0, Lio/polyvpn/MainActivity$Bridge$9;->val$url:Ljava/lang/String;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 2

    .line 671
    iget-object v0, p0, Lio/polyvpn/MainActivity$Bridge$9;->this$1:Lio/polyvpn/MainActivity$Bridge;

    iget-object v0, v0, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    iget-object v1, p0, Lio/polyvpn/MainActivity$Bridge$9;->val$url:Ljava/lang/String;

    invoke-static {v0, v1}, Lio/polyvpn/MainActivity;->access$200(Lio/polyvpn/MainActivity;Ljava/lang/String;)V

    return-void
.end method
