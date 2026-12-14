class BW_PlayerReplicationInfo extends KFPlayerReplicationInfo;

var int DarkStarSoulCount;
var bool bDarkRampageActivate;

replication
{
    reliable if (bNetDirty && Role == ROLE_Authority)
        DarkStarSoulCount,
        bDarkRampageActivate;
}