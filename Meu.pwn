#include <a_samp>
#define DONO "SeuNick"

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
            SendClientMessage(playerid, 0xFFFF00FF, "Modo admin LIGADO. Veja /acmds");
        }
        return 1;
    }

    if (!strcmp(cmd, "/acmds", true))
    {
        new lista[512];
        strcat(lista, "/admin - liga e desliga o modo admin\n/ir ID - vai ate o jogador\n/trazer ID - puxa o jogador\n");
        strcat(lista, "/vida ID - enche vida e colete\n/congelar ID - congela e descongela\n/kick ID motivo\n/ban ID motivo\n");
        strcat(lista, "/carro MODELO - cria veiculo (400 a 611)\n/dcarro - apaga seu veiculo\n/reparar - conserta o veiculo\n");
        strcat(lista, "/aviso texto - anuncio para todos\n/limparchat - limpa o chat");
        ShowPlayerDialog(playerid, 3, DIALOG_STYLE_MSGBOX, "Comandos de Admin", lista, "Fechar", "");
        return 1;
    }

    if (!ModoAdmin[playerid])
    {
        SendClientMessage(playerid, 0xFF3333FF, "Ligue o modo admin primeiro: /admin");
        return 1;
    }

    if (precisaAlvo)
    {
        new alvo = strval(params), p;
        while (params[p] >= '0' && params[p] <= '9') p++;
        if (p == 0 || params[p] > ' ' || !IsPlayerConnected(alvo))
        {
            SendClientMessage(playerid, 0xFF3333FF, "Use: /comando ID (veja o ID no placar).");
            return 1;
        }
        while (params[p] == ' ') p++;

        if (!strcmp(cmd, "/ir", true)) Levar(playerid, alvo);
        else if (!strcmp(cmd, "/trazer", true)) Levar(alvo, playerid);
        else if (!strcmp(cmd, "/vida", true))
        {
            if (ModoAdmin[alvo]) SetPlayerHealth(alvo, 100000.0);
            else SetPlayerHealth(alvo, 100.0);
            SetPlayerArmour(alvo, 100.0);
        }
        else if (!strcmp(cmd, "/congelar", true))
        {
            Congelado[alvo] = !Congelado[alvo];
            TogglePlayerControllable(alvo, !Congelado[alvo]);
        }
        else
        {
            if (EhAdmin(alvo))
            {
                SendClientMessage(playerid, 0xFF3333FF, "Voce nao pode punir um admin.");
                return 1;
            }
            new nome[MAX_PLAYER_NAME], msg[144], motivo[64] = "nao informado";
            new banir = !strcmp(cmd, "/ban", true);
            GetPlayerName(alvo, nome, sizeof(nome));
            if (params[p]) strmid(motivo, params, p, strlen(params), sizeof(motivo));
            if (banir) format(msg, sizeof(msg), "%s foi banido. Motivo: %s", nome, motivo);
            else format(msg, sizeof(msg), "%s foi expulso. Motivo: %s", nome, motivo);
            SendClientMessageToAll(0xFF6600FF, msg);
            SetTimerEx("Expulsar", 500, false, "ii", alvo, banir);
            return 1;
        }
        SendClientMessage(playerid, 0x33FF33FF, "Feito!");
        return 1;
    }

    if (!strcmp(cmd, "/carro", true))
    {
        new modelo = strval(params);
        if (modelo < 400 || modelo > 611)
        {
            SendClientMessage(playerid, 0xFF3333FF, "Use: /carro MODELO (ex: /carro 411)");
            return 1;
        }
        new Float:x, Float:y, Float:z, Float:a;
        GetPlayerPos(playerid, x, y, z);
        GetPlayerFacingAngle(playerid, a);
        ApagarCarro(playerid);
        CarroAdmin[playerid] = CreateVehicle(modelo, x, y, z, a, -1, -1, -1);
        LinkVehicleToInterior(CarroAdmin[playerid], GetPlayerInterior(playerid));
        SetVehicleVirtualWorld(CarroAdmin[playerid], GetPlayerVirtualWorld(playerid));
        PutPlayerInVehicle(playerid, CarroAdmin[playerid], 0);
    }
    else if (!strcmp(cmd, "/dcarro", true)) ApagarCarro(playerid);
    else if (!strcmp(cmd, "/reparar", true))
    {
        if (IsPlayerInAnyVehicle(playerid)) RepairVehicle(GetPlayerVehicleID(playerid));
    }
    else if (!strcmp(cmd, "/aviso", true))
    {
        if (!params[0])
        {
            SendClientMessage(playerid, 0xFF3333FF, "Use: /aviso texto");
            return 1;
        }
        new msg[144];
        format(msg, sizeof(msg), "[AVISO] %s", params);
        SendClientMessageToAll(0xFFFF00FF, msg);
    }
    else
    {
        for (new l = 0; l < 30; l++) SendClientMessageToAll(-1, " ");
    }
    return 1;
}

public Expulsar(playerid, banir)
{
    if (banir) Ban(playerid);
    else Kick(playerid);
    return 1;
}

public OnPlayerClickMap(playerid, Float:fX, Float:fY, Float:fZ)
{
    if (ModoAdmin[playerid]) SetPlayerPosFindZ(playerid, fX, fY, fZ);
    return 1;
}

public OnDialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    if (dialogid != 1 && dialogid != 2) return 0;
    if (Logado[playerid]) return 1;
    if (!response) return Kick(playerid);

    new arquivo[48], salt[17], hash[65], dados[90];
    ArquivoConta(playerid, arquivo, sizeof(arquivo));

    if (dialogid == 2)
    {
        if (strlen(inputtext) < 4 || strlen(inputtext) > 30)
        {
            MostrarLogin(playerid);
            return 1;
        }
        for (new i = 0; i < 16; i++) salt[i] = 'A' + random(26);
        SHA256_PassHash(inputtext, salt, hash, sizeof(hash));

        new File:f = fopen(arquivo, io_write);
        if (!f)
        {
            SendClientMessage(playerid, -1, "Erro ao salvar a conta.");
            return 1;
        }
        fwrite(f, salt);
        fwrite(f, hash);
        fclose(f);
        Entrar(playerid);
        return 1;
    }

    new File:f = fopen(arquivo, io_read);
    if (!f) return 1;
    fread(f, dados);
    fclose(f);

    for (new i = 0; i < 16; i++) salt[i] = dados[i];
    SHA256_PassHash(inputtext, salt, hash, sizeof(hash));

    if (strlen(dados) >= 80 && !strcmp(hash, dados[16], false, 64))
    {
        Entrar(playerid);
    }
    else
    {
        Tentativas[playerid]++;
        if (Tentativas[playerid] >= 3) return Kick(playerid);
        SendClientMessage(playerid, -1, "Senha errada!");
        MostrarLogin(playerid);
    }
    return 1;
}
