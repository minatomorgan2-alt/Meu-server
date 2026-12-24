#include <a_samp>
#define DONO "Morgan"

new bool:Logado[MAX_PLAYERS];
new bool:ModoAdmin[MAX_PLAYERS];
new bool:Congelado[MAX_PLAYERS];
new SkinAntiga[MAX_PLAYERS];
new Tentativas[MAX_PLAYERS];
new CarroAdmin[MAX_PLAYERS];
new Text3D:Etiqueta[MAX_PLAYERS];

forward Expulsar(playerid, banir);

main() {}

stock EhAdmin(playerid)
{
    if (IsPlayerAdmin(playerid)) return 1;
    new nome[MAX_PLAYER_NAME];
    GetPlayerName(playerid, nome, sizeof(nome));
    return !strcmp(nome, DONO, false);
}

stock ArquivoConta(playerid, arquivo[], tam)
{
    new nome[MAX_PLAYER_NAME];
    GetPlayerName(playerid, nome, sizeof(nome));
    format(arquivo, tam, "conta_%s.txt", nome);
}

stock MostrarLogin(playerid)
{
    new arquivo[48];
    ArquivoConta(playerid, arquivo, sizeof(arquivo));
    if (fexist(arquivo))
        ShowPlayerDialog(playerid, 1, DIALOG_STYLE_PASSWORD, "Login", "Digite sua senha:", "Entrar", "Sair");
    else
        ShowPlayerDialog(playerid, 2, DIALOG_STYLE_PASSWORD, "Cadastro", "Crie uma senha (4 a 30 letras):", "Criar", "Sair");
}

stock Entrar(playerid)
{
    Logado[playerid] = true;
    SendClientMessage(playerid, 0x33FF33FF, "Bem-vindo!");
    SetSpawnInfo(playerid, 255, 0, 1682.5, -2328.0, 13.55, 0.0, 0, 0, 0, 0, 0, 0);
    SpawnPlayer(playerid);
}

stock ApagarCarro(playerid)
{
    if (CarroAdmin[playerid]) DestroyVehicle(CarroAdmin[playerid]);
    CarroAdmin[playerid] = 0;
}

stock LigarAdmin(playerid)
{
    ModoAdmin[playerid] = true;
    SkinAntiga[playerid] = GetPlayerSkin(playerid);
    SetPlayerSkin(playerid, 217);
    SetPlayerHealth(playerid, 100000.0);
    Etiqueta[playerid] = Create3DTextLabel("ADMIN EM SERVICO", 0xFF3333FF, 0.0, 0.0, 0.0, 30.0, 0, 0);
    Attach3DTextLabelToPlayer(Etiqueta[playerid], playerid, 0.0, 0.0, 0.4);
}

stock DesligarAdmin(playerid)
{
    ModoAdmin[playerid] = false;
    SetPlayerSkin(playerid, SkinAntiga[playerid]);
    SetPlayerHealth(playerid, 100.0);
    Delete3DTextLabel(Etiqueta[playerid]);
}

stock Levar(quem, destino)
{
    new Float:x, Float:y, Float:z;
    GetPlayerPos(destino, x, y, z);
    SetPlayerInterior(quem, GetPlayerInterior(destino));
    SetPlayerVirtualWorld(quem, GetPlayerVirtualWorld(destino));
    SetPlayerPos(quem, x + 1.5, y, z);
}

public OnGameModeInit()
{
    AddPlayerClass(0, 1682.5, -2328.0, 13.55, 0.0, 0, 0, 0, 0, 0, 0);
    return 1;
}

public OnPlayerConnect(playerid)
{
    Logado[playerid] = false;
    ModoAdmin[playerid] = false;
    Congelado[playerid] = false;
    Tentativas[playerid] = 0;
    CarroAdmin[playerid] = 0;
    MostrarLogin(playerid);
    return 1;
}

public OnPlayerDisconnect(playerid, reason)
{
    ApagarCarro(playerid);
    if (ModoAdmin[playerid]) Delete3DTextLabel(Etiqueta[playerid]);
    ModoAdmin[playerid] = false;
    Logado[playerid] = false;
    return 1;
}

public OnPlayerRequestSpawn(playerid)
{
    if (!Logado[playerid]) return 0;
    return 1;
}

public OnPlayerSpawn(playerid)
{
    if (ModoAdmin[playerid])
    {
        SetPlayerSkin(playerid, 217);
        SetPlayerHealth(playerid, 100000.0);
    }
    if (Congelado[playerid]) TogglePlayerControllable(playerid, 0);
    return 1;
}

public OnPlayerText(playerid, text[])
{
    if (!Logado[playerid]) return 0;
    new nome[MAX_PLAYER_NAME], msg[144];
    GetPlayerName(playerid, nome, sizeof(nome));
    format(msg, sizeof(msg), "%s [%d]: %s", nome, playerid, text);
    SendClientMessageToAll(-1, msg);
    return 0;
}

public OnPlayerCommandText(playerid, cmdtext[])
{
    if (!Logado[playerid]) return 1;

    new cmd[20], params[128], i;
    while (cmdtext[i] > ' ' && i < 19)
    {
        cmd[i] = cmdtext[i];
        i++;
    }
    while (cmdtext[i] == ' ') i++;
    strmid(params, cmdtext, i, strlen(cmdtext), sizeof(params));

    new bool:precisaAlvo = false;
    if (!strcmp(cmd, "/ir", true) || !strcmp(cmd, "/trazer", true)) precisaAlvo = true;
    if (!strcmp(cmd, "/vida", true) || !strcmp(cmd, "/congelar", true)) precisaAlvo = true;
    if (!strcmp(cmd, "/kick", true) || !strcmp(cmd, "/ban", true)) precisaAlvo = true;

    if (!precisaAlvo && strcmp(cmd, "/admin", true) && strcmp(cmd, "/acmds", true)
        && strcmp(cmd, "/carro", true) && strcmp(cmd, "/dcarro", true)
        && strcmp(cmd, "/reparar", true) && strcmp(cmd, "/aviso", true)
        && strcmp(cmd, "/limparchat", true)) return 0;

    if (!EhAdmin(playerid))
    {
        SendClientMessage(playerid, 0xFF3333FF, "Voce nao e admin.");
        return 1;
    }

    if (!strcmp(cmd, "/admin", true))
    {
        if (ModoAdmin[playerid])
        {
            DesligarAdmin(playerid);
            SendClientMessage(playerid, 0xFFFF00FF, "Modo admin DESLIGADO.");
        }
        else
        {
            LigarAdmin(playerid);
            SendClientMessage(playerid, 0xFFFF00FF, "Modo admin LIGn Kick(playerid);
        SendClientMessage(playerid, -1, "Senha errada!");
        MostrarLogin(playerid);
    }
    return 1;
}
