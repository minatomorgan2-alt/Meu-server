#include <a_samp>

main() {}

forward Nascer(playerid);
public Nascer(playerid)
{
    SpawnPlayer(playerid);
    return 1;
}

public OnGameModeInit()
{
    AddPlayerClass(0, 1682.5, -2328.0, 13.55, 0.0, 0, 0, 0, 0, 0, 0);
    return 1;
}

public OnPlayerConnect(playerid)
{
    SendClientMessage(playerid, -1, "Bem-vindo!");
    return 1;
}

public OnPlayerRequestClass(playerid, classid)
{
    SetSpawnInfo(playerid, 255, 0, 1682.5, -2328.0, 13.55, 0.0, 0, 0, 0, 0, 0, 0);
    SetTimerEx("Nascer", 500, false, "i", playerid);
    return 1;
}
