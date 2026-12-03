.class Lio/polyvpn/MainActivity$2;
.super Landroid/webkit/WebChromeClient;
.source "MainActivity.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lio/polyvpn/MainActivity;->onCreate(Landroid/os/Bundle;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lio/polyvpn/MainActivity;


# direct methods
.method constructor <init>(Lio/polyvpn/MainActivity;)V
    .locals 0

    .line 99
    iput-object p1, p0, Lio/polyvpn/MainActivity$2;->this$0:Lio/polyvpn/MainActivity;

    invoke-direct {p0}, Landroid/webkit/WebChromeClient;-><init>()V

    return-void
.end method


# virtual methods
.method public onShowFileChooser(Landroid/webkit/WebView;Landroid/webkit/ValueCallback;Landroid/webkit/WebChromeClient$FileChooserParams;)Z
    .locals 1
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Landroid/webkit/WebView;",
            "Landroid/webkit/ValueCallback<",
            "[",
            "Landroid/net/Uri;",
            ">;",
            "Landroid/webkit/WebChromeClient$FileChooserParams;",
            ")Z"
        }
    .end annotation

    .line 102
    iget-object p1, p0, Lio/polyvpn/MainActivity$2;->this$0:Lio/polyvpn/MainActivity;

    invoke-static {p1}, Lio/polyvpn/MainActivity;->access$100(Lio/polyvpn/MainActivity;)Landroid/webkit/ValueCallback;

    move-result-object p1

    const/4 p3, 0x0

    if-eqz p1, :cond_0

    iget-object p1, p0, Lio/polyvpn/MainActivity$2;->this$0:Lio/polyvpn/MainActivity;

    invoke-static {p1}, Lio/polyvpn/MainActivity;->access$100(Lio/polyvpn/MainActivity;)Landroid/webkit/ValueCallback;

    move-result-object p1

    invoke-interface {p1, p3}, Landroid/webkit/ValueCallback;->onReceiveValue(Ljava/lang/Object;)V

    .line 103
    :cond_0
    iget-object p1, p0, Lio/polyvpn/MainActivity$2;->this$0:Lio/polyvpn/MainActivity;

    invoke-static {p1, p2}, Lio/polyvpn/MainActivity;->access$102(Lio/polyvpn/MainActivity;Landroid/webkit/ValueCallback;)Landroid/webkit/ValueCallback;

    .line 104
    new-instance p1, Landroid/content/Intent;

    const-string p2, "android.intent.action.GET_CONTENT"

    invoke-direct {p1, p2}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V

    .line 105
    const-string p2, "android.intent.category.OPENABLE"

    invoke-virtual {p1, p2}, Landroid/content/Intent;->addCategory(Ljava/lang/String;)Landroid/content/Intent;

    .line 106
    const-string p2, "image/*"

    invoke-virtual {p1, p2}, Landroid/content/Intent;->setType(Ljava/lang/String;)Landroid/content/Intent;

    .line 108
    :try_start_0
    iget-object p2, p0, Lio/polyvpn/MainActivity$2;->this$0:Lio/polyvpn/MainActivity;

    invoke-static {p1, p3}, Landroid/content/Intent;->createChooser(Landroid/content/Intent;Ljava/lang/CharSequence;)Landroid/content/Intent;

    move-result-object p1

    const/16 v0, 0x4d

    invoke-virtual {p2, p1, v0}, Lio/polyvpn/MainActivity;->startActivityForResult(Landroid/content/Intent;I)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    const/4 p1, 0x1

    return p1

    .line 110
    :catch_0
    iget-object p1, p0, Lio/polyvpn/MainActivity$2;->this$0:Lio/polyvpn/MainActivity;

    invoke-static {p1, p3}, Lio/polyvpn/MainActivity;->access$102(Lio/polyvpn/MainActivity;Landroid/webkit/ValueCallback;)Landroid/webkit/ValueCallback;

    const/4 p1, 0x0

    return p1
.end method
