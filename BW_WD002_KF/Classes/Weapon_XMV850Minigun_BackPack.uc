class Weapon_XMV850Minigun_BackPack extends Actor;

var() rotator BackPackRotation;
var() vector BackPackOffset;

defaultproperties
{
    DrawType=DT_StaticMesh
    StaticMesh=StaticMesh'BWKF_WD002_XMV_SM.pickups.XMV850_MainBackpack_SM'
    bOnlyDrawIfAttached=True
    bOwnerNoSee=False
    bHidden=False
    bHardAttach=True

    bCollideActors=False
    bBlockActors=False
    bBlockPlayers=False
    bBlockProjectiles=False

    Physics=PHYS_None

    BackPackOffset=(X=-15.000000,Y=2.000000)
    BackPackRotation=(Yaw=-16384,Roll=16384)

    DrawScale=0.230000

    RemoteRole=ROLE_SimulatedProxy
    bNetTemporary=False
}