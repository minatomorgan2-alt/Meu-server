#include <a_samp>
#define DONO "SeuNick"

// ===== CRIACAO DE PERSONAGEM =====
#define COR_BOTAO   0x333A4AFF
#define COR_ATIVO   0x1F8FE0FF
#define COR_CAMPO   0x222733FF

#define TD_FUNDO      0
#define TD_PAINEL     1
#define TD_BARRA      2
#define TD_TITULO     3
#define TD_ROT_NOME   4
#define TD_CX_NOME    5
#define TD_NOME       6
#define TD_ROT_SOBRE  7
#define TD_CX_SOBRE   8
#define TD_SOBRE      9
#define TD_ROT_GENERO 10
#define TD_CX_MASC    11
#define TD_MASC       12
#define TD_CX_FEM     13
#define TD_FEM        14
#define TD_PREVIA     15
#define TD_ESTILO     16
#define TD_CX_ANT     17
#define TD_ANT        18
#define TD_CX_GIRAR   19
#define TD_GIRAR      20
#define TD_CX_PROX    21
#define TD_PROX       22
#define TD_CX_OK      23
#define TD_OK         24
#define TD_AVISO      25
#define TOTAL_TD      26

new const SkinsPersonagem[2][3] = {
    {154, 26, 23},  // masculino: surfista, mochileiro, casual
    {138, 93, 12}   // feminino: praia, casual, elegante
};
new const NomesEstilo[2][3][] = {
    {"Surfista", "Viajante", "Casual"},
    {"Praiana", "Urbana", "Elegante"}
};

new PlayerText:TDP[MAX_PLAYERS][TOTAL_TD];
new bool:Criando[MAX_PLAYERS];
new bool:TemPersonagem[MAX_PLAYERS];
new Editando[MAX_PLAYERS]; // 0 = nada, 1 = nome, 2 = sobrenome
new PersNome[MAX_PLAYERS][13];
new PersSobrenome[MAX_PLAYERS][13];
new PersGenero[MAX_PLAYERS]; // 0 = masculino, 1 = feminino
new PersOpcao[MAX_PLAYERS];
new PersSkin[MAX_PLAYERS];
new PersGiro[MAX_PLAYERS];

// ===== SISTEMA ORIGINAL =====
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

stock ArquivoPersonagem(playerid, arquivo[], tam)
{
    new nome[MAX_PLAYER_NAME];
    GetPlayerName(playerid, nome, sizeof(nome));
    format(arquivo, tam, "personagem_%s.txt", nome);
}

stock LimparLinha(texto[])
{
    new i = strlen(texto) - 1;
    while (i >= 0 && (texto[i] == '\r' || texto[i] == '\n' || texto[i] == ' '))
    {
        texto[i] = '\0';
        i--;
    }
}

stock bool:CarregarPersonagem(playerid)
{
    new arquivo[48], linha[32];
    ArquivoPersonagem(playerid, arquivo, sizeof(arquivo));
    if (!fexist(arquivo)) return false;

    new File:f = fopen(arquivo, io_read);
    if (!f) return false;

    new lidas;
    while (lidas < 4 && fread(f, linha))
    {
        LimparLinha(linha);
        if (lidas == 0) format(PersNome[playerid], 13, "%s", linha);
        else if (lidas == 1) format(PersSobrenome[playerid], 13, "%s", linha);
        else if (lidas == 2) PersGenero[playerid] = strval(linha);
        else PersSkin[playerid] = strval(linha);
        lidas++;
    }
    fclose(f);

    if (lidas < 4 || !PersNome[playerid][0] || !PersSobrenome[playerid][0]) return false;
    if (PersGenero[playerid] < 0 || PersGenero[playerid] > 1) return false;
    if (PersSkin[playerid] < 0 || PersSkin[playerid] > 311) return false;
    return true;
}

stock bool:SalvarPersonagem(playerid)
{
    new arquivo[48], dados[64];
    ArquivoPersonagem(playerid, arquivo, sizeof(arquivo));
    new File:f = fopen(arquivo, io_write);
    if (!f) return false;
    format(dados, sizeof(dados), "%s\n%s\n%d\n%d\n", PersNome[playerid],
        PersSobrenome[playerid], PersGenero[playerid], PersSkin[playerid]);
    fwrite(f, dados);
    fclose(f);
    return true;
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

stock PrepararSpawn(playerid, skin)
{
    SetSpawnInfo(playerid, 255, skin, 1682.5, -2328.0, 13.55, 0.0, 0, 0, 0, 0, 0, 0);
}

stock Entrar(playerid)
{
    Logado[playerid] = true;
    SendClientMessage(playerid, 0x33FF33FF, "Bem-vindo!");

    if (CarregarPersonagem(playerid))
    {
        TemPersonagem[playerid] = true;
        new msg[80];
        format(msg, sizeof(msg), "Personagem carregado: %s %s", PersNome[playerid], PersSobrenome[playerid]);
        SendClientMessage(playerid, 0x33FF33FF, msg);
        PrepararSpawn(playerid, PersSkin[playerid]);
        SpawnPlayer(playerid);
    }
    else AbrirCriacao(playerid);
}

// ===== INTERFACE DE CRIACAO =====
stock CriarCaixa(playerid, id, Float:x, Float:y, Float:largura, Float:altura, cor, bool:clicavel = false)
{
    TDP[playerid][id] = CreatePlayerTextDraw(playerid, x, y, "_");
    PlayerTextDrawLetterSize(playerid, TDP[playerid][id], 0.0, altura / 9.0);
    PlayerTextDrawTextSize(playerid, TDP[playerid][id], x + largura, altura);
    PlayerTextDrawUseBox(playerid, TDP[playerid][id], 1);
    PlayerTextDrawBoxColor(playerid, TDP[playerid][id], cor);
    PlayerTextDrawSetSelectable(playerid, TDP[playerid][id], clicavel);
}

stock CriarTexto(playerid, id, Float:x, Float:y, const texto[], Float:tam, alinhamento = 2)
{
    TDP[playerid][id] = CreatePlayerTextDraw(playerid, x, y, texto);
    PlayerTextDrawLetterSize(playerid, TDP[playerid][id], tam, tam * 4.5);
    PlayerTextDrawAlignment(playerid, TDP[playerid][id], alinhamento);
    PlayerTextDrawColor(playerid, TDP[playerid][id], -1);
    PlayerTextDrawFont(playerid, TDP[playerid][id], 1);
    PlayerTextDrawSetProportional(playerid, TDP[playerid][id], 1);
    PlayerTextDrawSetOutline(playerid, TDP[playerid][id], 1);
    PlayerTextDrawBackgroundColor(playerid, TDP[playerid][id], 0x000000FF);
}

stock CriarInterface(playerid)
{
    CriarCaixa(playerid, TD_FUNDO, 0.0, 0.0, 640.0, 448.0, 0x05070CDD);
    CriarCaixa(playerid, TD_PAINEL, 95.0, 130.0, 450.0, 280.0, 0x12151DF5);
    CriarCaixa(playerid, TD_BARRA, 95.0, 130.0, 450.0, 26.0, COR_ATIVO);
    CriarTexto(playerid, TD_TITULO, 320.0, 135.0, "CRIACAO DE PERSONAGEM", 0.38);

    CriarTexto(playerid, TD_ROT_NOME, 112.0, 167.0, "NOME (toque para digitar)", 0.2, 1);
    CriarCaixa(playerid, TD_CX_NOME, 112.0, 181.0, 196.0, 18.0, COR_CAMPO, true);
    CriarTexto(playerid, TD_NOME, 210.0, 184.0, "_", 0.25);

    CriarTexto(playerid, TD_ROT_SOBRE, 112.0, 208.0, "SOBRENOME (toque para digitar)", 0.2, 1);
    CriarCaixa(playerid, TD_CX_SOBRE, 112.0, 222.0, 196.0, 18.0, COR_CAMPO, true);
    CriarTexto(playerid, TD_SOBRE, 210.0, 225.0, "_", 0.25);

    CriarTexto(playerid, TD_ROT_GENERO, 112.0, 252.0, "GENERO", 0.2, 1);
    CriarCaixa(playerid, TD_CX_MASC, 112.0, 267.0, 92.0, 20.0, COR_BOTAO, true);
    CriarTexto(playerid, TD_MASC, 158.0, 271.0, "MASCULINO", 0.23);
    CriarCaixa(playerid, TD_CX_FEM, 216.0, 267.0, 92.0, 20.0, COR_BOTAO, true);
    CriarTexto(playerid, TD_FEM, 262.0, 271.0, "FEMININO", 0.23);

    // Pre-visualizacao 3D da skin
    TDP[playerid][TD_PREVIA] = CreatePlayerTextDraw(playerid, 360.0, 162.0, "_");
    PlayerTextDrawFont(playerid, TDP[playerid][TD_PREVIA], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawLetterSize(playerid, TDP[playerid][TD_PREVIA], 0.0, 0.0);
    PlayerTextDrawTextSize(playerid, TDP[playerid][TD_PREVIA], 150.0, 160.0);
    PlayerTextDrawUseBox(playerid, TDP[playerid][TD_PREVIA], 1);
    PlayerTextDrawColor(playerid, TDP[playerid][TD_PREVIA], -1);
    PlayerTextDrawBackgroundColor(playerid, TDP[playerid][TD_PREVIA], COR_CAMPO);
    PlayerTextDrawSetPreviewModel(playerid, TDP[playerid][TD_PREVIA], SkinsPersonagem[0][0]);
    PlayerTextDrawSetPreviewRot(playerid, TDP[playerid][TD_PREVIA], -10.0, 0.0, 0.0, 1.0);

    CriarTexto(playerid, TD_ESTILO, 435.0, 326.0, "_", 0.25);

    CriarCaixa(playerid, TD_CX_ANT, 360.0, 344.0, 32.0, 20.0, COR_BOTAO, true);
    CriarTexto(playerid, TD_ANT, 376.0, 348.0, "<<", 0.25);
    CriarCaixa(playerid, TD_CX_GIRAR, 404.0, 344.0, 62.0, 20.0, COR_BOTAO, true);
    CriarTexto(playerid, TD_GIRAR, 435.0, 348.0, "GIRAR", 0.23);
    CriarCaixa(playerid, TD_CX_PROX, 478.0, 344.0, 32.0, 20.0, COR_BOTAO, true);
    CriarTexto(playerid, TD_PROX, 494.0, 348.0, ">>", 0.25);

    CriarCaixa(playerid, TD_CX_OK, 220.0, 376.0, 200.0, 22.0, 0x22A85AFF, true);
    CriarTexto(playerid, TD_OK, 320.0, 381.0, "CRIAR PERSONAGEM", 0.28);

    CriarTexto(playerid, TD_AVISO, 210.0, 312.0, "_", 0.19);
}

stock Aviso(playerid, const texto[])
{
    PlayerTextDrawSetString(playerid, TDP[playerid][TD_AVISO], texto);
}

stock AtualizarInterface(playerid)
{
    new g = PersGenero[playerid], o = PersOpcao[playerid], estilo[32];

    PlayerTextDrawSetString(playerid, TDP[playerid][TD_NOME],
        PersNome[playerid][0] ? PersNome[playerid] : ("..."));
    PlayerTextDrawSetString(playerid, TDP[playerid][TD_SOBRE],
        PersSobrenome[playerid][0] ? PersSobrenome[playerid] : ("..."));

    // Mudar a cor de uma caixa exige mostrar de novo
    PlayerTextDrawBoxColor(playerid, TDP[playerid][TD_CX_MASC], g == 0 ? COR_ATIVO : COR_BOTAO);
    PlayerTextDrawBoxColor(playerid, TDP[playerid][TD_CX_FEM], g == 1 ? COR_ATIVO : COR_BOTAO);
    PlayerTextDrawShow(playerid, TDP[playerid][TD_CX_MASC]);
    PlayerTextDrawShow(playerid, TDP[playerid][TD_CX_FEM]);
    PlayerTextDrawShow(playerid, TDP[playerid][TD_MASC]);
    PlayerTextDrawShow(playerid, TDP[playerid][TD_FEM]);

    PersSkin[playerid] = SkinsPersonagem[g][o];
    PlayerTextDrawSetPreviewModel(playerid, TDP[playerid][TD_PREVIA], PersSkin[playerid]);
    PlayerTextDrawSetPreviewRot(playerid, TDP[playerid][TD_PREVIA], -10.0, 0.0, float(PersGiro[playerid]), 1.0);
    PlayerTextDrawShow(playerid, TDP[playerid][TD_PREVIA]);

    format(estilo, sizeof(estilo), "%s (%d/3)", NomesEstilo[g][o], o + 1);
    PlayerTextDrawSetString(playerid, TDP[playerid][TD_ESTILO], estilo);
}

stock AbrirCriacao(playerid)
{
    Criando[playerid] = true;
    TemPersonagem[playerid] = false;
    Editando[playerid] = 0;
    PersNome[playerid][0] = '\0';
    PersSobrenome[playerid][0] = '\0';
    PersGenero[playerid] = 0;
    PersOpcao[playerid] = 0;
    PersGiro[playerid] = 0;

    TogglePlayerSpectating(playerid, 1); // esconde a tela de escolha de classe
    for (new i = 0; i < 20; i++) SendClientMessage(playerid, -1, " ");

    CriarInterface(playerid);
    for (new i = 0; i < TOTAL_TD; i++) PlayerTextDrawShow(playerid, TDP[playerid][i]);
    AtualizarInterface(playerid);
    SelectTextDraw(playerid, 0xFFCC00FF);
}

stock FinalizarCriacao(playerid)
{
    if (!PersNome[playerid][0] || !PersSobrenome[playerid][0])
    {
        Aviso(playerid, "~r~Preencha o nome e o sobrenome.");
        return 1;
    }
    if (!SalvarPersonagem(playerid))
    {
        Aviso(playerid, "~r~Erro ao salvar. Tente de novo.");
        return 1;
    }

    Criando[playerid] = false;
    TemPersonagem[playerid] = true;
    Editando[playerid] = 0;
    CancelSelectTextDraw(playerid);
    for (new i = 0; i < TOTAL_TD; i++) PlayerTextDrawDestroy(playerid, TDP[playerid][i]);

    SendClientMessage(playerid, 0x33FF33FF, "Personagem criado! Bom jogo.");
    PrepararSpawn(playerid, PersSkin[playerid]);
    TogglePlayerSpectating(playerid, 0); // sair do modo espectador ja faz o spawn
    return 1;
}

// Recebe pelo chat o nome ou sobrenome
stock ReceberNome(playerid, const text[])
{
    if (!Editando[playerid])
    {
        SendClientMessage(playerid, 0xFFFF00FF, "Toque no campo NOME ou SOBRENOME primeiro.");
        return 1;
    }

    new tam = strlen(text);
    new bool:valido = (tam >= 2 && tam <= 12);
    for (new i = 0; valido && i < tam; i++)
    {
        if (!(('a' <= text[i] <= 'z') || ('A' <= text[i] <= 'Z'))) valido = false;
    }
    if (!valido)
    {
        SendClientMessage(playerid, 0xFF3333FF, "Use de 2 a 12 letras, sem espacos, acentos ou numeros.");
        return 1;
    }

    new final[13];
    format(final, sizeof(final), "%s", text);
    final[0] = toupper(final[0]);
    for (new i = 1; i < tam; i++) final[i] = tolower(final[i]);

    if (Editando[playerid] == 1) format(PersNome[playerid], 13, "%s", final);
    else format(PersSobrenome[playerid], 13, "%s", final);

    Editando[playerid] = 0;
    Aviso(playerid, "~g~Salvo no campo!");
    AtualizarInterface(playerid);
    return 1;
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
    Criando[playerid] = false;
    TemPersonagem[playerid] = false;
    Editando[playerid] = 0;
    MostrarLogin(playerid);
    return 1;
}

public OnPlayerDisconnect(playerid, reason)
{
    ApagarCarro(playerid);
    if (ModoAdmin[playerid]) Delete3DTextLabel(Etiqueta[playerid]);
    ModoAdmin[playerid] = false;
    Logado[playerid] = false;
    Criando[playerid] = false;
    TemPersonagem[playerid] = false;
    return 1;
}

public OnPlayerRequestSpawn(playerid)
{
    if (!Logado[playerid] || Criando[playerid]) return 0;
    return 1;
}

public OnPlayerSpawn(playerid)
{
    if (ModoAdmin[playerid])
    {
        SetPlayerSkin(playerid, 217);
        SetPlayerHealth(playerid, 100000.0);
    }
    else if (TemPersonagem[playerid]) SetPlayerSkin(playerid, PersSkin[playerid]);
    if (Congelado[playerid]) TogglePlayerControllable(playerid, 0);
    return 1;
}

public OnPlayerText(playerid, text[])
{
    if (!Logado[playerid]) return 0;
    if (Criando[playerid])
    {
        ReceberNome(playerid, text);
        return 0;
    }
    new nome[MAX_PLAYER_NAME], msg[144];
    GetPlayerName(playerid, nome, sizeof(nome));
    format(msg, sizeof(msg), "%s [%d]: %s", nome, playerid, text);
    SendClientMessageToAll(-1, msg);
    return 0;
}

public OnPlayerClickTextDraw(playerid, Text:clickedid)
{
    // Se apertar ESC durante a criacao, o cursor volta
    if (Criando[playerid] && clickedid == Text:INVALID_TEXT_DRAW)
    {
        SelectTextDraw(playerid, 0xFFCC00FF);
        return 1;
    }
    return 0;
}

public OnPlayerClickPlayerTextDraw(playerid, PlayerText:playertextid)
{
    if (!Criando[playerid]) return 0;

    if (playertextid == TDP[playerid][TD_CX_NOME])
    {
        Editando[playerid] = 1;
        Aviso(playerid, "~y~Digite o NOME no chat.");
        SendClientMessage(playerid, 0xFFFF00FF, "Abra o chat e digite o NOME do personagem.");
    }
    else if (playertextid == TDP[playerid][TD_CX_SOBRE])
    {
        Editando[playerid] = 2;
        Aviso(playerid, "~y~Digite o SOBRENOME no chat.");
        SendClientMessage(playerid, 0xFFFF00FF, "Abra o chat e digite o SOBRENOME do personagem.");
    }
    else if (playertextid == TDP[playerid][TD_CX_MASC] || playertextid == TDP[playerid][TD_CX_FEM])
    {
        PersGenero[playerid] = (playertextid == TDP[playerid][TD_CX_FEM]) ? 1 : 0;
        PersOpcao[playerid] = 0;
        AtualizarInterface(playerid);
    }
    else if (playertextid == TDP[playerid][TD_CX_ANT])
    {
        PersOpcao[playerid] = (PersOpcao[playerid] + 2) % 3;
        AtualizarInterface(playerid);
    }
    else if (playertextid == TDP[playerid][TD_CX_PROX])
    {
        PersOpcao[playerid] = (PersOpcao[playerid] + 1) % 3;
        AtualizarInterface(playerid);
    }
    else if (playertextid == TDP[playerid][TD_CX_GIRAR])
    {
        PersGiro[playerid] = (PersGiro[playerid] + 45) % 360;
        AtualizarInterface(playerid);
    }
    else if (playertextid == TDP[playerid][TD_CX_OK]) FinalizarCriacao(playerid);
    return 1;
}

public OnPlayerCommandText(playerid, cmdtext[])
{
    if (!Logado[playerid]) return 1;
    if (Criando[playerid])
    {
        SendClientMessage(playerid, 0xFF3333FF, "Termine de criar seu personagem primeiro.");
        return 1;
    }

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

        // So kick e ban funcionam em quem ainda esta criando o personagem
        if (Criando[alvo] && strcmp(cmd, "/kick", true) && strcmp(cmd, "/ban", true))
        {
            SendClientMessage(playerid, 0xFF3333FF, "Esse jogador ainda esta criando o personagem.");
            return 1;
        }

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
