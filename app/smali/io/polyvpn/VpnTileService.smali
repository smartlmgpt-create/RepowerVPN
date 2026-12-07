.class public Lio/polyvpn/VpnTileService;
.super Landroid/service/quicksettings/TileService;
.source "VpnTileService.java"


# direct methods
.method public constructor <init>()V
    .locals 0

    invoke-direct {p0}, Landroid/service/quicksettings/TileService;-><init>()V

    return-void
.end method

.method private updateTileState()V
    .locals 8

    invoke-virtual {p0}, Lio/polyvpn/VpnTileService;->getQsTile()Landroid/service/quicksettings/Tile;

    move-result-object v0

    if-eqz v0, :done

    sget-object v1, Lio/polyvpn/VpnSvc;->state:Ljava/lang/String;

    const-string v2, "connected"

    invoke-virtual {v1, v2}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v1

    const/4 v2, 0x2

    const/4 v3, 0x1

    if-eqz v1, :inactive

    invoke-virtual {v0, v2}, Landroid/service/quicksettings/Tile;->setState(I)V

    goto :state_set

    :inactive
    invoke-virtual {v0, v3}, Landroid/service/quicksettings/Tile;->setState(I)V

    :state_set
    const-string v1, "app"

    const/4 v4, 0x0

    invoke-virtual {p0, v1, v4}, Lio/polyvpn/VpnTileService;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v1

    const-string v4, "lang"

    const-string v5, "fa"

    invoke-interface {v1, v4, v5}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    const-string v4, "رپاور"

    const-string v5, "قطع · برای اتصال بزنید"

    const-string v6, "متصل · برای قطع بزنید"

    :label
    const-string v2, "en"

    invoke-virtual {v2, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :check_ru

    const-string v4, "Repower"

    const-string v5, "Disconnected · tap to connect"

    const-string v6, "Connected · tap to disconnect"

    goto :set_label

    :check_ru
    const-string v2, "ru"

    invoke-virtual {v2, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :set_label

    const-string v4, "Repower"

    const-string v5, "Отключено · нажмите для подключения"

    const-string v6, "Подключено · нажмите для отключения"

    :set_label
    const-string v7, "tileLabel"

    invoke-static {p0, v7, v4}, Lio/polyvpn/ContentPackManager;->getNativeText(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v0, v4}, Landroid/service/quicksettings/Tile;->setLabel(Ljava/lang/CharSequence;)V

    sget v1, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v2, 0x1d

    if-lt v1, v2, :update

    sget-object v1, Lio/polyvpn/VpnSvc;->state:Ljava/lang/String;

    const-string v2, "connected"

    invoke-virtual {v1, v2}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :subtitle_disconnected

    const-string v7, "tileConnected"

    invoke-static {p0, v7, v6}, Lio/polyvpn/ContentPackManager;->getNativeText(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v0, v6}, Landroid/service/quicksettings/Tile;->setSubtitle(Ljava/lang/CharSequence;)V

    goto :update

    :subtitle_disconnected
    const-string v7, "tileDisconnected"

    invoke-static {p0, v7, v5}, Lio/polyvpn/ContentPackManager;->getNativeText(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v0, v5}, Landroid/service/quicksettings/Tile;->setSubtitle(Ljava/lang/CharSequence;)V

    goto :update

    :update
    invoke-virtual {v0}, Landroid/service/quicksettings/Tile;->updateTile()V

    :done
    return-void
.end method


# virtual methods
.method public onClick()V
    .locals 3

    invoke-super {p0}, Landroid/service/quicksettings/TileService;->onClick()V

    new-instance v0, Landroid/content/Intent;

    const-class v1, Lio/polyvpn/MainActivity;

    invoke-direct {v0, p0, v1}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V

    const-string v1, "io.repower.vpn.TILE_TOGGLE"

    invoke-virtual {v0, v1}, Landroid/content/Intent;->setAction(Ljava/lang/String;)Landroid/content/Intent;

    const/high16 v1, 0x30000000

    invoke-virtual {v0, v1}, Landroid/content/Intent;->addFlags(I)Landroid/content/Intent;

    invoke-virtual {p0, v0}, Lio/polyvpn/VpnTileService;->startActivityAndCollapse(Landroid/content/Intent;)V

    return-void
.end method

.method public onStartListening()V
    .locals 0

    invoke-super {p0}, Landroid/service/quicksettings/TileService;->onStartListening()V

    invoke-direct {p0}, Lio/polyvpn/VpnTileService;->updateTileState()V

    return-void
.end method

.method public onStopListening()V
    .locals 0

    invoke-super {p0}, Landroid/service/quicksettings/TileService;->onStopListening()V

    return-void
.end method
