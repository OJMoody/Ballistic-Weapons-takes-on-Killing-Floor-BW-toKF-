class Weapon_RSDarkStar_SoulMarker extends Actor;

//=============================================================================
// ATTRIBUTION
//=============================================================================

var Pawn DarkStarInstigator;
var Controller DarkStarController;


//=============================================================================
// INITIALIZATION
//=============================================================================

function Initialize(Pawn Victim, Pawn NewInstigator)
{
    if (Victim == None || NewInstigator == None)
        return;

    SetBase(Victim);
    SetLocation(Victim.Location);

    SetAttribution(NewInstigator);
}

function SetAttribution(Pawn NewInstigator)
{
    if (NewInstigator == None)
        return;

    DarkStarInstigator = NewInstigator;
    DarkStarController = NewInstigator.Controller;

    SetTimer(12.0, false);
}


//=============================================================================
// CLEANUP
//=============================================================================

event Timer()
{
    Destroy();
}


defaultproperties
{
    bHidden=True
    bCollideActors=False
    bBlockActors=False
    bBlockPlayers=False
    RemoteRole=ROLE_None
}