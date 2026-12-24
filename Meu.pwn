#include <a_samp>

new bool:Logado[MAX_PLAYERS];
new Tentativas[MAX_PLAYERS];

main() {}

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
    SendClientMessage(playerid, -1, "Bem-vindo!");
    SetSpawnInfo(playerid, 255, 0, 1682.5, -2328.0, 13.55, 0.0, 0, 0, 0, 0, 0, 0);
    SpawnPlayer(playerid);
}

public OnGameModeInit()
{
    AddPlayerClass(0, 1682.5, -2328.0, 13.55, 0.0, 0, 0, 0, 0, 0, 0);
    return 1;
}

public OnPlayerConnect(playerid)
{
    Logado[playerid] = false;
    Tentativas[playerid] = 0;
    MostrarLogin(playerid);
    return 1;
}

public OnPlayerRequestSpawn(playerid)
{
    if (!Logado[playerid]) return 0;
    return 1;
}

public OnPlayerText(playerid, text[])
{
    if (!Logado[playerid]) return 0;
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
