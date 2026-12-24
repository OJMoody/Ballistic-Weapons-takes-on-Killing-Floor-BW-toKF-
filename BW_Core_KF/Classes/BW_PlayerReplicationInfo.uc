class BW_PlayerReplicationInfo extends KFPlayerReplicationInfo;

var int DarkStarSoulCount;
var bool bDarkRampageActivate;
var bool bUseBWHands;
var byte WeaponModeMemory;

//=============================================================================
// WEAPON MODE MEMORY
//=============================================================================

struct BWWeaponModeMemoryType
{
	var string WeaponClassName;
	var string ModeID;
};

var array<BWWeaponModeMemoryType> SessionWeaponModeMemory;


//=============================================================================
// SLOT MEMORY
//=============================================================================

struct BWSlotMemoryType
{
    var string WeaponClassName;
    var byte InventoryGroup;
};

var array<BWSlotMemoryType> SessionSlotMemory;


//=============================================================================
// WEAPON MODE MEMORY - GET
//=============================================================================

function bool GetWeaponModeMemory(string WeaponClassName, out string ModeID)
{
    local int i;

    for (i = 0; i < SessionWeaponModeMemory.Length; i++)
    {
        if (SessionWeaponModeMemory[i].WeaponClassName ~= WeaponClassName)
        {
            ModeID = SessionWeaponModeMemory[i].ModeID;
            return true;
        }
    }

    return false;
}


//=============================================================================
// SLOT MEMORY - GET
//=============================================================================

function bool GetSlotMemory(string WeaponClassName, out byte InventoryGroup)
{
    local int i;

    for (i = 0; i < SessionSlotMemory.Length; i++)
    {
        if (SessionSlotMemory[i].WeaponClassName ~= WeaponClassName)
        {
            InventoryGroup = SessionSlotMemory[i].InventoryGroup;
            return true;
        }
    }

    return false;
}


//=============================================================================
// WEAPON MODE MEMORY - SET
//=============================================================================

function SetWeaponModeMemory(string WeaponClassName, string ModeID)
{
    local int i;
    local int Index;

    if (WeaponClassName == "" || ModeID == "")
        return;

    Index = -1;

    for (i = 0; i < SessionWeaponModeMemory.Length; i++)
    {
        if (SessionWeaponModeMemory[i].WeaponClassName ~= WeaponClassName)
        {
            Index = i;
            break;
        }
    }

    if (Index == -1)
    {
        Index = SessionWeaponModeMemory.Length;
        SessionWeaponModeMemory.Length = Index + 1;
    }

    SessionWeaponModeMemory[Index].WeaponClassName = WeaponClassName;
    SessionWeaponModeMemory[Index].ModeID = ModeID;
}


//=============================================================================
// SLOT MEMORY - SET
//=============================================================================

function SetSlotMemory(string WeaponClassName, byte InventoryGroup)
{
    local int i;
    local int Index;

    if (WeaponClassName == "")
        return;

    Index = -1;

    for (i = 0; i < SessionSlotMemory.Length; i++)
    {
        if (SessionSlotMemory[i].WeaponClassName ~= WeaponClassName)
        {
            Index = i;
            break;
        }
    }

    if (Index == -1)
    {
        Index = SessionSlotMemory.Length;
        SessionSlotMemory.Length = Index + 1;
    }

    SessionSlotMemory[Index].WeaponClassName = WeaponClassName;
    SessionSlotMemory[Index].InventoryGroup = Clamp(InventoryGroup, 1, 5);
}


//=============================================================================
// REPLICATION
//=============================================================================

replication
{
	reliable if (bNetDirty && Role == ROLE_Authority)
		DarkStarSoulCount,
		bDarkRampageActivate;
}