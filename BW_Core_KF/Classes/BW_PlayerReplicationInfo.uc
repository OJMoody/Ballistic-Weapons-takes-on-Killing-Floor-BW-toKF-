class BW_PlayerReplicationInfo extends KFPlayerReplicationInfo;

var int DarkStarSoulCount;
var bool bDarkRampageActivate;
var int HVCOverheatOverlayRevision;
var bool bUseBWHands;
var byte WeaponModeMemory;
var bool bBWMutActive;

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
// WEAPON CAMO PREFERENCE SYNC
//=============================================================================

var string WeaponCamoPreferenceWeapon;
var byte WeaponCamoPreferenceIndex;
var int WeaponCamoPreferenceRevision;

struct BWWeaponCamoPreferenceType
{
    var string WeaponClassName;
    var byte CamoIndex;
    var bool bRandom;
    var bool bPreferenceSet;
};

var array<BWWeaponCamoPreferenceType> WeaponCamoPreferences;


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
// WEAPON CAMO PREFERENCE - QUEUE UPDATE
//=============================================================================

function QueueWeaponCamoPreferenceUpdate(string WeaponClassName, byte CamoIndex)
{
    if (Role != ROLE_Authority || WeaponClassName == "")
        return;

    WeaponCamoPreferenceWeapon = WeaponClassName;
    WeaponCamoPreferenceIndex = CamoIndex;
    WeaponCamoPreferenceRevision++;
}

function SetWeaponCamoPreference(string WeaponClassName, byte CamoIndex, bool bRandom)
{
    local int i;
    local int Index;

    if (Role != ROLE_Authority || WeaponClassName == "")
        return;

    Index = -1;

    for (i = 0; i < WeaponCamoPreferences.Length; i++)
    {
        if (WeaponCamoPreferences[i].WeaponClassName ~= WeaponClassName)
        {
            Index = i;
            break;
        }
    }

    if (Index == -1)
    {
        Index = WeaponCamoPreferences.Length;
        WeaponCamoPreferences.Length = Index + 1;
    }

    WeaponCamoPreferences[Index].WeaponClassName = WeaponClassName;
    WeaponCamoPreferences[Index].CamoIndex = CamoIndex;
    WeaponCamoPreferences[Index].bRandom = bRandom;
    WeaponCamoPreferences[Index].bPreferenceSet = true;
}

function bool GetWeaponCamoPreference(string WeaponClassName, out byte CamoIndex, out byte RandomMode)
{
    local int i;

    if (WeaponClassName == "")
        return false;

    for (i = 0; i < WeaponCamoPreferences.Length; i++)
    {
        if (WeaponCamoPreferences[i].WeaponClassName ~= WeaponClassName
            && WeaponCamoPreferences[i].bPreferenceSet)
        {
            CamoIndex = WeaponCamoPreferences[i].CamoIndex;
            RandomMode = byte(WeaponCamoPreferences[i].bRandom);
            return true;
        }
    }

    return false;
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
// HVC OVERHEAT OVERLAY REQUEST
//=============================================================================

function RequestHVCOverheatOverlay()
{
    if (Role != ROLE_Authority)
        return;

    HVCOverheatOverlayRevision++;

    NetUpdateTime = Level.TimeSeconds - 1;
}


//=============================================================================
// REPLICATION
//=============================================================================

replication
{
    reliable if (bNetDirty && Role == ROLE_Authority)
        DarkStarSoulCount,
        bDarkRampageActivate,
        WeaponCamoPreferenceWeapon,
        WeaponCamoPreferenceIndex,
        WeaponCamoPreferenceRevision,
        bBWMutActive,
        HVCOverheatOverlayRevision;
}