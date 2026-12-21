class BW_PlayerReplicationInfo extends KFPlayerReplicationInfo;

var int DarkStarSoulCount;
var bool bDarkRampageActivate;
var bool bUseBWHands;

replication
{
    reliable if (bNetDirty && Role == ROLE_Authority)
        DarkStarSoulCount,
        bDarkRampageActivate;
}