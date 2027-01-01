class BW_KFPlayerController extends KFPlayerController;

//=============================================================================
// Preferences
//=============================================================================

var() config bool bUseBWHands;
var() config bool bAutoSwitchOnEmpty;
var bool bEnableClassicBehindView;
var() config byte WeaponModeMemory;
var BallisticWeapon LastWeaponModeMemoryWeapon;
var() config byte SlotMemoryMode;
var int LastWeaponCamoPreferenceRevision;
var int LastHVCOverheatOverlayRevision;


//=============================================================================
// CUSTOM CONTROLS
//=============================================================================

var() config bool bUseCustomControls;
var() config byte CustomWeaponModeKey;
var() config byte CustomMeleeFireKey;


//=============================================================================
// WEAPON MODE MEMORY
//=============================================================================

struct BWWeaponModeMemoryType
{
    var string WeaponClassName;
    var string ModeID;
};

var config array<BWWeaponModeMemoryType> GlobalWeaponModeMemory;


//=============================================================================
// GLOBAL SLOT MEMORY
//=============================================================================

struct BWSlotMemoryType
{
    var string WeaponClassName;
    var byte InventoryGroup;
};

var config array<BWSlotMemoryType> GlobalSlotMemory;
var array<BWSlotMemoryType> SessionSlotMemory;


//=============================================================================
// GLOBAL CAMO PREFERENCE
//=============================================================================

struct BWWeaponCamoPreferenceType
{
    var string WeaponClassName;
    var byte CamoIndex;
    var bool bRandom;
};

var config array<BWWeaponCamoPreferenceType> GlobalWeaponCamoPreferences;
var array<BWWeaponCamoPreferenceType> ServerWeaponCamoPreferences;
var bool bCamoPreferencesSynced;

var bool bCamoPreferencesSyncPending;
var bool bServerCamoPreferencesReady;
var bool bClientCamoPreferencesReady;


//=============================================================================
// THIRD-PERSON CAMERA
//=============================================================================

enum EThirdPersonCameraMode
{
    TPCM_FirstPerson,
    TPCM_RightShoulder,
    TPCM_LeftShoulder
};

var EThirdPersonCameraMode ThirdPersonCameraMode;
var byte CameraPerspective;

var bool bWelderUseHeld;
var bool bWelderUseInteractionInstalled;

var() config float ThirdPersonDistance;
var() config float ThirdPersonHeight;
var() config float ThirdPersonShoulderOffset;
var() config float ThirdPersonCameraCollisionRadius;
var() config float ThirdPersonTransitionTime;

var Pawn ThirdPersonVisibilityPawn;
var bool bOriginalOwnerNoSee;
var bool bHasSavedOwnerNoSee;

// Camera transition
var bool bThirdPersonCameraTransitioning;
var float ThirdPersonTransitionStartTime;
var vector ThirdPersonTransitionStartLocation;
var bool bKeepThirdPersonVisualsDuringTransition;
var() config float ThirdPersonTransitionInvisiblePercent;
var float ThirdPersonTransitionInvisibleTime;
var bool bHideThirdPersonAtEndOfTransition;

var bool bDarkRampageActivate;
var Weapon_RSDarkStar_Horns DarkRampageHorns;
var Weapon_RSDarkStar_RedOverlay DarkRampageRedOverlay;
var Weapon_RSDarkStar_ImmolatingAura DarkRampageAura;

var Weapon_HVCLightningGun_OverheatOverlay HVCOverheatOverlay;

//=============================================================================
// SOUL SYSTEMS
//=============================================================================

replication
{
    reliable if (bNetOwner && Role == ROLE_Authority)
        CameraPerspective;

    reliable if (Role == ROLE_Authority)
        ClientSelectWD200;
	
	reliable if (Role < ROLE_Authority)
		ServerTrySelectWD200;
		
	reliable if (Role == ROLE_Authority)
		ClientInstallWelderUseInteraction;
		
	reliable if (Role == ROLE_Authority)
		bDarkRampageActivate;
		
	reliable if (Role < ROLE_Authority)
		ServerActivateDevilWithin;
		
	reliable if (bNetOwner && Role == ROLE_Authority)
		bEnableClassicBehindView;
		
	reliable if (Role < ROLE_Authority)
		ServerSetWeaponModeMemory,
		ServerSetSlotMemory;
		
	reliable if (Role == ROLE_Authority)
		ClientStartDarkRampageOverlay,
		ClientStopDarkRampageOverlay;
		
	reliable if (Role < ROLE_Authority)
		ServerSetWeaponCamoPreference;
		
	reliable if (Role < ROLE_Authority)
		ServerFinishCamoPreferenceSync;
		
	reliable if (Role == ROLE_Authority)
		ClientStartHVCOverheatOverlay;
		
	reliable if (Role == ROLE_Authority)
		ClientCamoPreferencesSyncComplete, ClientUpdateWeaponCamoPreference;
}

function SetPawnClass(string inClass, string inCharacter)
{
    PawnClass = class'BW_KFPawn';

    inCharacter = class'KFGameType'.Static.GetValidCharacter(inCharacter);
    PawnSetupRecord = class'xUtil'.static.FindPlayerRecord(inCharacter);
    PlayerReplicationInfo.SetCharacterName(inCharacter);
}

simulated event PostBeginPlay()
{
    local BW_PlayerReplicationInfo BWPRI;

    // Set the custom PRI before the inherited Controller.PostBeginPlay()
    // creates the PlayerReplicationInfo.
    PlayerReplicationInfoClass = class'BW_Core_KF.BW_PlayerReplicationInfo';

    Super.PostBeginPlay();

    BWPRI = BW_PlayerReplicationInfo(PlayerReplicationInfo);

    if (BWPRI != None)
        BWPRI.bUseBWHands = bUseBWHands;
}


//=============================================================================
// WEAPON MODE MEMORY - CLIENT SAVE AND RESTORE
//=============================================================================

event PlayerTick(float DeltaTime)
{
    local BallisticWeapon BW;
    local BW_PlayerReplicationInfo BWPRI;
    local string ModeID;
    local int i;

    //=========================================================================
    // LOCAL SERVER CAMO PREFERENCE INITIALISATION
    //=========================================================================

    if (Role == ROLE_Authority
        && Level.NetMode != NM_DedicatedServer
        && !bServerCamoPreferencesReady)
    {
        for (i = 0; i < GlobalWeaponCamoPreferences.Length; i++)
        {
            ServerSetWeaponCamoPreference(
                GlobalWeaponCamoPreferences[i].WeaponClassName,
                GlobalWeaponCamoPreferences[i].CamoIndex,
                byte(GlobalWeaponCamoPreferences[i].bRandom)
            );
        }

        bServerCamoPreferencesReady = true;
		bClientCamoPreferencesReady = true;

		if (BW_KFPawn(Pawn) != None && BW_KFPawn(Pawn).bStartingCamosPending)
			BW_KFPawn(Pawn).ApplyStartingInventoryCamos();
    }

    //=========================================================================
    // CLIENT CAMO PREFERENCE SYNCHRONISATION
    //=========================================================================

    if (Role < ROLE_Authority && Player != None && !bCamoPreferencesSynced)
    {
        for (i = 0; i < GlobalWeaponCamoPreferences.Length; i++)
        {
            ServerSetWeaponCamoPreference(
                GlobalWeaponCamoPreferences[i].WeaponClassName,
                GlobalWeaponCamoPreferences[i].CamoIndex,
                byte(GlobalWeaponCamoPreferences[i].bRandom)
            );
        }

        ServerFinishCamoPreferenceSync();
        bCamoPreferencesSynced = true;
    }

    //=========================================================================
    // WEAPON MODE MEMORY
    //=========================================================================

    if (Level.NetMode != NM_DedicatedServer && Pawn != None)
    {
        BW = BallisticWeapon(Pawn.Weapon);
        BWPRI = BW_PlayerReplicationInfo(PlayerReplicationInfo);

        if (BW != None && BWPRI != None)
        {
            // Save Global weapon mode.
            if (BW.bWeaponModeMemoryPending)
            {
                BW.bWeaponModeMemoryPending = false;

                if (WeaponModeMemory == 2
                    && BW.IsWeaponModeMemoryEligible(BW.CurrentWeaponMode)
                    && BW.WeaponModes[BW.CurrentWeaponMode].ModeID != "")
                {
                    SetGlobalWeaponModeMemory(
                        string(BW.Class.Name),
                        BW.WeaponModes[BW.CurrentWeaponMode].ModeID
                    );
                }
            }

            // Restore Global weapon mode when a weapon is brought up.
            if (BW.bWeaponModeMemoryRestorePending)
            {
                BW.bWeaponModeMemoryRestorePending = false;

                if (WeaponModeMemory == 1)
                    BW.ServerRestoreSessionWeaponModeMemory();
                else if (WeaponModeMemory == 2)
                {
                    if (GetGlobalWeaponModeMemory(string(BW.Class.Name), ModeID))
                        BW.ServerRestoreWeaponModeMemory(ModeID);
                }
            }
        }
    }

	 //=========================================================================
	 // WEAPON CAMO PREFERENCE CONVERSION SYNC
	 //=========================================================================

	if (Role == ROLE_Authority)
		ProcessWeaponCamoPreferenceUpdate();

	//=========================================================================
    // HVC OVERHEAT OVERLAY SYNCHRONISATION
    //=========================================================================

    if (Role < ROLE_Authority)
    {
        BWPRI = BW_PlayerReplicationInfo(PlayerReplicationInfo);

        if (BWPRI != None
            && BWPRI.HVCOverheatOverlayRevision != LastHVCOverheatOverlayRevision)
        {
            LastHVCOverheatOverlayRevision = BWPRI.HVCOverheatOverlayRevision;

            ClientStartHVCOverheatOverlay();
        }
    }

    Super.PlayerTick(DeltaTime);
}


//=============================================================================
// WEAPON MODE MEMORY - GET GLOBAL
//=============================================================================

function bool GetGlobalWeaponModeMemory(string WeaponClassName, out string ModeID)
{
    local int i;

    for (i = 0; i < GlobalWeaponModeMemory.Length; i++)
    {
        if (GlobalWeaponModeMemory[i].WeaponClassName ~= WeaponClassName)
        {
            ModeID = GlobalWeaponModeMemory[i].ModeID;
            return true;
        }
    }

    return false;
}


//=============================================================================
// WEAPON MODE MEMORY - SET GLOBAL
//=============================================================================

function SetGlobalWeaponModeMemory(string WeaponClassName, string ModeID)
{
    local int i;
    local int Index;

    if (WeaponClassName == "" || ModeID == "")
        return;

    Index = -1;

    for (i = 0; i < GlobalWeaponModeMemory.Length; i++)
    {
        if (GlobalWeaponModeMemory[i].WeaponClassName ~= WeaponClassName)
        {
            Index = i;
            break;
        }
    }

    if (Index == -1)
    {
        Index = GlobalWeaponModeMemory.Length;
        GlobalWeaponModeMemory.Length = Index + 1;
    }

    GlobalWeaponModeMemory[Index].WeaponClassName = WeaponClassName;
    GlobalWeaponModeMemory[Index].ModeID = ModeID;

    SaveConfig();
}


//=============================================================================
// GLOBAL SLOT MEMORY - GET
//=============================================================================

function bool GetGlobalSlotMemory(string WeaponClassName, out byte InventoryGroup)
{
    local int i;

    for (i = 0; i < GlobalSlotMemory.Length; i++)
    {
        if (GlobalSlotMemory[i].WeaponClassName ~= WeaponClassName)
        {
            InventoryGroup = GlobalSlotMemory[i].InventoryGroup;
            return true;
        }
    }

    return false;
}


//=============================================================================
// GLOBAL SLOT MEMORY - SET
//=============================================================================

function SetGlobalSlotMemory(string WeaponClassName, byte InventoryGroup)
{
    local int i;
    local int Index;

    if (WeaponClassName == "")
        return;

    Index = -1;

    for (i = 0; i < GlobalSlotMemory.Length; i++)
    {
        if (GlobalSlotMemory[i].WeaponClassName ~= WeaponClassName)
        {
            Index = i;
            break;
        }
    }

    if (Index == -1)
    {
        Index = GlobalSlotMemory.Length;
        GlobalSlotMemory.Length = Index + 1;
    }

    GlobalSlotMemory[Index].WeaponClassName = WeaponClassName;
    GlobalSlotMemory[Index].InventoryGroup = Clamp(InventoryGroup, 1, 5);

    SaveConfig();
}

//=============================================================================
// GLOBAL CAMO PREFERENCE - GET
//=============================================================================

function bool GetGlobalWeaponCamoPreference(string WeaponClassName, out byte CamoIndex, out byte RandomMode)
{
    local int i;

    for (i = 0; i < GlobalWeaponCamoPreferences.Length; i++)
    {
        if (GlobalWeaponCamoPreferences[i].WeaponClassName ~= WeaponClassName)
        {
            CamoIndex = GlobalWeaponCamoPreferences[i].CamoIndex;
            RandomMode = byte(GlobalWeaponCamoPreferences[i].bRandom);
            return true;
        }
    }

    return false;
}


//=============================================================================
// GLOBAL CAMO PREFERENCE - SET
//=============================================================================

function SetGlobalWeaponCamoPreference(string WeaponClassName, byte CamoIndex, bool bRandom)
{
    local int i;
    local int Index;

    if (WeaponClassName == "")
        return;

    Index = -1;

    for (i = 0; i < GlobalWeaponCamoPreferences.Length; i++)
    {
        if (GlobalWeaponCamoPreferences[i].WeaponClassName ~= WeaponClassName)
        {
            Index = i;
            break;
        }
    }

    if (Index == -1)
    {
        Index = GlobalWeaponCamoPreferences.Length;
        GlobalWeaponCamoPreferences.Length = Index + 1;
    }

    GlobalWeaponCamoPreferences[Index].WeaponClassName = WeaponClassName;
    GlobalWeaponCamoPreferences[Index].CamoIndex = CamoIndex;
    GlobalWeaponCamoPreferences[Index].bRandom = bRandom;

    SaveConfig();
}


//=============================================================================
// WEAPON CAMO PREFERENCE - SERVER UPDATE
//=============================================================================

function ServerSetWeaponCamoPreference(string WeaponClassName, byte CamoIndex, byte RandomMode)
{
    local int i;
    local int Index;

    if (Role != ROLE_Authority || WeaponClassName == "")
        return;

    Index = -1;

    for (i = 0; i < ServerWeaponCamoPreferences.Length; i++)
    {
        if (ServerWeaponCamoPreferences[i].WeaponClassName ~= WeaponClassName)
        {
            Index = i;
            break;
        }
    }

    if (Index == -1)
    {
        Index = ServerWeaponCamoPreferences.Length;
        ServerWeaponCamoPreferences.Length = Index + 1;
    }

    ServerWeaponCamoPreferences[Index].WeaponClassName = WeaponClassName;
    ServerWeaponCamoPreferences[Index].CamoIndex = CamoIndex;
    ServerWeaponCamoPreferences[Index].bRandom = (RandomMode != 0);
	
	// Mirror the preference into the player's replicated runtime data.
	if (BW_PlayerReplicationInfo(PlayerReplicationInfo) != None)
	{
		BW_PlayerReplicationInfo(PlayerReplicationInfo).SetWeaponCamoPreference(
			WeaponClassName,
			CamoIndex,
			(RandomMode != 0)
		);
	}
}


//=============================================================================
// WEAPON CAMO PREFERENCE - SERVER GET
//=============================================================================

function bool GetServerWeaponCamoPreference(string WeaponClassName, out byte CamoIndex, out byte RandomMode)
{
    local int i;

    for (i = 0; i < ServerWeaponCamoPreferences.Length; i++)
    {
        if (ServerWeaponCamoPreferences[i].WeaponClassName ~= WeaponClassName)
        {
            CamoIndex = ServerWeaponCamoPreferences[i].CamoIndex;
            RandomMode = byte(ServerWeaponCamoPreferences[i].bRandom);
            return true;
        }
    }

    return false;
}


//=============================================================================
// WEAPON CAMO PREFERENCE - CONVERSION SYNC
//=============================================================================

function SyncWeaponCamoPreference(string WeaponClassName, byte CamoIndex)
{
    if (Role != ROLE_Authority || WeaponClassName == "")
        return;

    // Update the server's preference for future purchases.
    ServerSetWeaponCamoPreference(WeaponClassName, CamoIndex, 0);

    // Update the local config when running as a listen server or standalone.
    if (Level.NetMode != NM_DedicatedServer)
        SetGlobalWeaponCamoPreference(WeaponClassName, CamoIndex, false);

    // Update the owning client's persistent config.
    ClientUpdateWeaponCamoPreference(WeaponClassName, CamoIndex);
}

function ClientUpdateWeaponCamoPreference(string WeaponClassName, byte CamoIndex)
{
    if (Role == ROLE_Authority || WeaponClassName == "")
        return;

    SetGlobalWeaponCamoPreference(WeaponClassName, CamoIndex, false);
}


//=============================================================================
// WEAPON CAMO PREFERENCE - PROCESS QUEUED UPDATE
//=============================================================================

function ProcessWeaponCamoPreferenceUpdate()
{
    local BW_PlayerReplicationInfo BWPRI;

    if (Role != ROLE_Authority)
        return;

    BWPRI = BW_PlayerReplicationInfo(PlayerReplicationInfo);

    if (BWPRI == None)
        return;

    if (BWPRI.WeaponCamoPreferenceRevision == LastWeaponCamoPreferenceRevision)
        return;

    LastWeaponCamoPreferenceRevision = BWPRI.WeaponCamoPreferenceRevision;

    SyncWeaponCamoPreference(
        BWPRI.WeaponCamoPreferenceWeapon,
        BWPRI.WeaponCamoPreferenceIndex
    );
}


//=============================================================================
// WEAPON CAMO PREFERENCE - SYNC COMPLETE
//=============================================================================

function ServerFinishCamoPreferenceSync()
{
    local BW_KFPawn BWP;

    if (Role != ROLE_Authority)
        return;

    bServerCamoPreferencesReady = true;

    // Apply starting inventory camos if the pawn was waiting for synchronisation.
    BWP = BW_KFPawn(Pawn);

    if (BWP != None && BWP.bStartingCamosPending)
        BWP.ApplyStartingInventoryCamos();

    ClientCamoPreferencesSyncComplete();
}

function ClientCamoPreferencesSyncComplete()
{
    if (Role == ROLE_Authority)
        return;

    bClientCamoPreferencesReady = true;
}


//=============================================================================
// SESSION SLOT MEMORY - GET
//=============================================================================

function bool GetSessionSlotMemory(string WeaponClassName, out byte InventoryGroup)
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
// SESSION SLOT MEMORY - SET
//=============================================================================

function SetSessionSlotMemory(string WeaponClassName, byte InventoryGroup)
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
// BUY MENU
//=============================================================================

function ShowBuyMenu(string wlTag, float maxweight)
{
    StopForceFeedback();

    ClientOpenMenu("BW_Muts_KF.BW_GUIBuyMenu",,wlTag,string(maxweight));
}


//=============================================================================
// CAMERA MODE CYCLING
//=============================================================================

exec function ToggleBehindView()
{
    if (CameraPerspective == 0)
        return;

    if (bEnableClassicBehindView)
    {
        if (CameraPerspective == 1)
        {
            bBehindView = true;
            LastPlayerCalcView = -1.0;
            return;
        }

        Super.ToggleBehindView();
        LastPlayerCalcView = -1.0;
        return;
    }

    CycleThirdPersonCamera();
}

function CycleThirdPersonCamera()
{
    local BallisticWeapon BW;
    local bool bWasThirdPerson;

    // First Person Only: prevent all perspective switching.
    if (CameraPerspective == 0)
        return;
	
	if (bEnableClassicBehindView)
        return;

    bWasThirdPerson = (ThirdPersonCameraMode != TPCM_FirstPerson);

    // Capture the current camera position before changing modes.
    if (Pawn != None && CalcViewActor != None)
    {
        ThirdPersonTransitionStartLocation = CalcViewLocation;
        ThirdPersonTransitionStartTime = Level.TimeSeconds;
        bThirdPersonCameraTransitioning = true;

        ThirdPersonTransitionInvisibleTime =
            ThirdPersonTransitionTime *
            (ThirdPersonTransitionInvisiblePercent / 100.0);
    }

    // Third Person Only: alternate between left and right shoulder.
    if (CameraPerspective == 1)
    {
        if (ThirdPersonCameraMode == TPCM_RightShoulder)
            ThirdPersonCameraMode = TPCM_LeftShoulder;
        else
            ThirdPersonCameraMode = TPCM_RightShoulder;
    }
    // First and Third Person: retain the original camera cycle.
    else
    {
        if (ThirdPersonCameraMode == TPCM_FirstPerson)
            ThirdPersonCameraMode = TPCM_RightShoulder;
        else if (ThirdPersonCameraMode == TPCM_RightShoulder)
            ThirdPersonCameraMode = TPCM_LeftShoulder;
        else
            ThirdPersonCameraMode = TPCM_FirstPerson;
    }

    // Only apply the invisible period when crossing between FP and TP.
    if (!bWasThirdPerson && ThirdPersonCameraMode != TPCM_FirstPerson)
    {
        bHideThirdPersonAtEndOfTransition = false;
    }
    else if (bWasThirdPerson && ThirdPersonCameraMode == TPCM_FirstPerson)
    {
        bHideThirdPersonAtEndOfTransition = true;
    }
    else
    {
        ThirdPersonTransitionInvisibleTime = 0.0;
        bHideThirdPersonAtEndOfTransition = false;
    }

    bKeepThirdPersonVisualsDuringTransition =
        bWasThirdPerson && ThirdPersonCameraMode == TPCM_FirstPerson;

    UpdateThirdPersonPawnVisibility();

    if (Pawn == None)
    {
        LastPlayerCalcView = -1.0;
        return;
    }

    BW = BallisticWeapon(Pawn.Weapon);

    if (BW != None && BW.bAimingRifle && BW.UsesModelScope())
    {
        if (ThirdPersonCameraMode == TPCM_FirstPerson)
            TransitionFOV(DefaultFOV, BW.ZoomTime);
        else
            TransitionFOV(BW.PlayerIronSightFOV, BW.ZoomTime);
    }

    LastPlayerCalcView = -1.0;
}

function SetCameraPerspective(byte NewPerspective)
{
    if (Role != ROLE_Authority)
        return;

    CameraPerspective = Min(NewPerspective, 2);

    ApplyCameraPerspective();
}

simulated function ApplyCameraPerspective()
{
    if (bEnableClassicBehindView)
    {
        ThirdPersonCameraMode = TPCM_FirstPerson;

        if (CameraPerspective == 1)
            bBehindView = true;
        else if (CameraPerspective == 0)
            bBehindView = false;
    }
    else
    {
        bBehindView = false;

        if (CameraPerspective == 1)
            ThirdPersonCameraMode = TPCM_RightShoulder;
        else
            ThirdPersonCameraMode = TPCM_FirstPerson;
    }

    LastPlayerCalcView = -1.0;
}


//=============================================================================
// THIRD-PERSON CAMERA CALCULATION
//=============================================================================

function CalcBWThirdPersonView(out vector CameraLocation, out rotator CameraRotation)
{
    local vector X;
    local vector Y;
    local vector Z;
    local vector DesiredLocation;
    local vector HitLocation;
    local vector HitNormal;
    local float ShoulderOffset;

    CameraRotation.Roll = 0;

    GetAxes(CameraRotation, X, Y, Z);

    if (ThirdPersonCameraMode == TPCM_RightShoulder)
        ShoulderOffset = ThirdPersonShoulderOffset;
    else
        ShoulderOffset = -ThirdPersonShoulderOffset;

    DesiredLocation = CameraLocation
        - X * ThirdPersonDistance
        + Y * ShoulderOffset
        + Z * ThirdPersonHeight;

    if (Trace(
        HitLocation,
        HitNormal,
        DesiredLocation,
        CameraLocation,
        false,
        vect(10,10,10)) != None)
    {
        CameraLocation = HitLocation + HitNormal * ThirdPersonCameraCollisionRadius;
    }
    else
    {
        CameraLocation = DesiredLocation;
    }
}


//=============================================================================
// THIRD-PERSON CAMERA AIM POINT
//=============================================================================

function bool GetBWThirdPersonAimPoint(float TraceRange, out vector AimPoint)
{
    local vector TraceEnd;
    local vector HitLocation;
    local vector HitNormal;
    local Actor HitActor;

    if (Pawn == None || ThirdPersonCameraMode == TPCM_FirstPerson || CalcViewActor == None)
        return false;

    // Trace from the final custom camera position along its viewing direction.
    TraceEnd = CalcViewLocation + vector(CalcViewRotation) * TraceRange;

    HitActor = Trace(HitLocation, HitNormal, TraceEnd, CalcViewLocation, true);

    if (HitActor != None)
        AimPoint = HitLocation;
    else
        AimPoint = TraceEnd;

    return true;
}

function UpdateBWThirdPersonAimPoint()
{
    local BallisticWeapon BW;
    local vector AimPoint;

    BW = BallisticWeapon(Pawn.Weapon);

    if (BW == None)
        return;

    BW.bBWThirdPersonAimPointValid = false;

    if (ThirdPersonCameraMode == TPCM_FirstPerson || Pawn == None)
        return;

    if (GetBWThirdPersonAimPoint(10000.0, AimPoint))
    {
        BW.BWThirdPersonAimPoint = AimPoint;
        BW.bBWThirdPersonAimPointValid = true;
    }
}


//=============================================================================
// THIRD-PERSON PAWN VISIBILITY
//=============================================================================

function UpdateThirdPersonPawnVisibility()
{
    local Pawn P;
    local BallisticWeapon BW;
    local float TransitionElapsed;

    P = Pawn;

    // Restore the previous pawn if possession has changed.
    if (ThirdPersonVisibilityPawn != P)
    {
        if (ThirdPersonVisibilityPawn != None && bHasSavedOwnerNoSee)
            ThirdPersonVisibilityPawn.bOwnerNoSee = bOriginalOwnerNoSee;

        ThirdPersonVisibilityPawn = P;
        bHasSavedOwnerNoSee = false;
    }

    if (P == None)
        return;
		
	// Classic Unreal Behindview visibility.
	if (bEnableClassicBehindView)
	{
		P.bOwnerNoSee = !bBehindView || bOriginalOwnerNoSee;

		BW = BallisticWeapon(P.Weapon);

		if (BW != None)
			BW.bBWThirdPersonCamera = false;

		return;
	}

    // Remember the pawn's original visibility setting.
    if (!bHasSavedOwnerNoSee)
    {
        bOriginalOwnerNoSee = P.bOwnerNoSee;
        bHasSavedOwnerNoSee = true;
    }

    TransitionElapsed = Level.TimeSeconds - ThirdPersonTransitionStartTime;

    // Handle the invisible period during FP/TP transitions.
    if (bThirdPersonCameraTransitioning &&
        ThirdPersonTransitionInvisibleTime > 0.0)
    {
        if (!bHideThirdPersonAtEndOfTransition &&
            TransitionElapsed < ThirdPersonTransitionInvisibleTime)
        {
            // FP -> TP: hide at the beginning.
            P.bOwnerNoSee = true;
        }
        else if (bHideThirdPersonAtEndOfTransition &&
            TransitionElapsed >= ThirdPersonTransitionTime -
            ThirdPersonTransitionInvisibleTime)
        {
            // TP -> FP: hide at the end.
            P.bOwnerNoSee = true;
        }
        else if (ThirdPersonCameraMode == TPCM_FirstPerson &&
            bKeepThirdPersonVisualsDuringTransition)
        {
            P.bOwnerNoSee = false;
        }
        else if (ThirdPersonCameraMode == TPCM_FirstPerson)
        {
            P.bOwnerNoSee = bOriginalOwnerNoSee;
        }
        else
        {
            P.bOwnerNoSee = false;
        }
    }
    else if (ThirdPersonCameraMode == TPCM_FirstPerson &&
        bKeepThirdPersonVisualsDuringTransition)
    {
        P.bOwnerNoSee = false;
    }
    else if (ThirdPersonCameraMode == TPCM_FirstPerson)
    {
        P.bOwnerNoSee = bOriginalOwnerNoSee;
    }
    else
    {
        P.bOwnerNoSee = false;
    }

    // Synchronise the equipped Ballistic weapon's rendering.
    BW = BallisticWeapon(P.Weapon);

    if (BW != None)
    {
        BW.bBWThirdPersonCamera =
            (ThirdPersonCameraMode != TPCM_FirstPerson ||
            bKeepThirdPersonVisualsDuringTransition);
    }

    // Release the saved visibility state after restoring first person.
    if (ThirdPersonCameraMode == TPCM_FirstPerson &&
        !bKeepThirdPersonVisualsDuringTransition &&
        !bThirdPersonCameraTransitioning)
    {
        bHasSavedOwnerNoSee = false;
    }
}


//=============================================================================
// PLAYER CAMERA
//=============================================================================

event PlayerCalcView(out actor ViewActor, out vector CameraLocation, out rotator CameraRotation)
{
    local vector CameraOrigin;
    local vector DesiredCameraLocation;
    local vector HitLocation;
    local vector HitNormal;
    local float TransitionAlpha;

    // Dedicated server does not need a rendered camera.
    if (Level.NetMode == NM_DedicatedServer)
    {
        Super.PlayerCalcView(ViewActor, CameraLocation, CameraRotation);
        return;
    }

    // Classic Unreal Behindview.
    // Let the engine handle the native camera completely.
    if (bEnableClassicBehindView)
    {
        ThirdPersonCameraMode = TPCM_FirstPerson;

        UpdateThirdPersonPawnVisibility();

        Super.PlayerCalcView(ViewActor, CameraLocation, CameraRotation);

        return;
    }

    // Enforce Third Person Only.
    if (CameraPerspective == 1 &&
        ThirdPersonCameraMode == TPCM_FirstPerson)
    {
        ApplyCameraPerspective();
    }

    UpdateThirdPersonPawnVisibility();

    // Reuse the cached camera result when it is still valid.
    if (LastPlayerCalcView == Level.TimeSeconds &&
        CalcViewActor != None &&
        CalcViewActor.Location == CalcViewActorLocation)
    {
        ViewActor = CalcViewActor;
        CameraLocation = CalcViewLocation;
        CameraRotation = CalcViewRotation;

        UpdateBWThirdPersonAimPoint();

        return;
    }

    // Preserve pawn-specific camera behaviour.
    if (Pawn(ViewTarget) != None && Pawn(ViewTarget).bSpecialCalcView)
    {
        if (Pawn(ViewTarget).SpecialCalcView(ViewActor, CameraLocation, CameraRotation))
        {
            CacheCalcView(ViewActor, CameraLocation, CameraRotation);
            return;
        }
    }

    // Let the engine handle invalid or non-pawn view targets.
    if (ViewTarget == None || ViewTarget.bDeleteMe || ViewTarget != Pawn)
    {
        Super.PlayerCalcView(ViewActor, CameraLocation, CameraRotation);
        return;
    }

    // Calculate the normal first-person camera position.
    ViewActor = ViewTarget;
    CameraLocation = ViewTarget.Location;

    CalcFirstPersonView(CameraLocation, CameraRotation);

    // Remember the camera origin for collision detection.
    CameraOrigin = CameraLocation;

    // Calculate the destination camera position.
    if (ThirdPersonCameraMode != TPCM_FirstPerson)
        CalcBWThirdPersonView(CameraLocation, CameraRotation);

    // Smoothly transition between the previous and destination positions.
    if (bThirdPersonCameraTransitioning)
    {
        if (ThirdPersonTransitionTime <= 0.0)
        {
            bThirdPersonCameraTransitioning = false;
        }
        else
        {
            TransitionAlpha = FClamp(
                (Level.TimeSeconds - ThirdPersonTransitionStartTime)
                / ThirdPersonTransitionTime,
                0.0,
                1.0);

            // Smoothstep easing.
            TransitionAlpha = TransitionAlpha * TransitionAlpha
                * (3.0 - 2.0 * TransitionAlpha);

            DesiredCameraLocation = ThirdPersonTransitionStartLocation
                + (CameraLocation - ThirdPersonTransitionStartLocation)
                * TransitionAlpha;

            // Maintain camera collision during the transition.
            if (Trace(
                HitLocation,
                HitNormal,
                DesiredCameraLocation,
                CameraOrigin,
                false,
                vect(10,10,10)) != None)
            {
                CameraLocation = HitLocation
                    + HitNormal * ThirdPersonCameraCollisionRadius;
            }
            else
            {
                CameraLocation = DesiredCameraLocation;
            }

            // Finish the transition.
            if (TransitionAlpha >= 1.0)
            {
                bThirdPersonCameraTransitioning = false;
                bKeepThirdPersonVisualsDuringTransition = false;

                UpdateThirdPersonPawnVisibility();
            }
        }
    }

    CacheCalcView(ViewActor, CameraLocation, CameraRotation);

    UpdateBWThirdPersonAimPoint();
}


function bool IsBWThirdPersonCameraActive()
{
    return ThirdPersonCameraMode != TPCM_FirstPerson;
}


//=============================================================================
// DARK STAR SOUL SYSTEM
//=============================================================================

function AddDarkStarSoul()
{
    local BW_PlayerReplicationInfo BWPRI;

    if (Role != ROLE_Authority)
        return;

    BWPRI = BW_PlayerReplicationInfo(PlayerReplicationInfo);

    if (BWPRI == None || BWPRI.DarkStarSoulCount >= 100)
        return;

    BWPRI.DarkStarSoulCount =
        Min(BWPRI.DarkStarSoulCount + 1, 100);

    BWPRI.NetUpdateTime = Level.TimeSeconds - 1;
}

function ServerActivateDevilWithin()
{
    local BW_PlayerReplicationInfo BWPRI;
    local Weapon_RSDarkStar_Main DarkStar;

    if (Role != ROLE_Authority || bDarkRampageActivate || Pawn == None)
        return;

    // Devil Within requires the Dark Star to be equipped.
    DarkStar = Weapon_RSDarkStar_Main(Pawn.Weapon);

    if (DarkStar == None)
        return;

    // Check that the player has accumulated 100 Souls.
    BWPRI = BW_PlayerReplicationInfo(PlayerReplicationInfo);

    if (BWPRI == None || BWPRI.DarkStarSoulCount < 100)
        return;

    // Activate Dark Rampage.
    bDarkRampageActivate = true;
	BW_PlayerReplicationInfo(PlayerReplicationInfo).bDarkRampageActivate = true;
	BW_KFPawn(Pawn).SetDarkStarMovementBonus(true);
	SpawnDarkRampageHorns();
	ClientStartDarkRampageOverlay();
	StartDarkRampageAura();

    // Play the weapon-owned activation sound.
    DarkStar.PlayDevilWithinActivateSound();

    // Drain one Soul every 0.5 seconds.
    SetTimer(0.5, true);

    NetUpdateTime = Level.TimeSeconds - 1;
}


event Timer()
{
    local BW_PlayerReplicationInfo BWPRI;

    if (Role != ROLE_Authority || !bDarkRampageActivate)
        return;

    BWPRI = BW_PlayerReplicationInfo(PlayerReplicationInfo);

    if (BWPRI == None)
    {
        EndDevilWithin();
        return;
    }

    // Cancel Devil Within if the Dark Star is put away or dropped.
    if (Pawn == None
        || Pawn.PendingWeapon != None
        || Pawn.Weapon == None
        || Pawn.Weapon.bDeleteMe
        || Weapon_RSDarkStar_Main(Pawn.Weapon) == None)
    {
        EndDevilWithin();
        return;
    }

    // Drain one Soul.
    BWPRI.DarkStarSoulCount = Max(0, BWPRI.DarkStarSoulCount - 2);

    BWPRI.NetUpdateTime = Level.TimeSeconds - 1;

    if (BWPRI.DarkStarSoulCount <= 0)
        EndDevilWithin();
}


function EndDevilWithin()
{
    local BW_PlayerReplicationInfo BWPRI;

    if (Role != ROLE_Authority || !bDarkRampageActivate)
        return;

    // Deactivate Devil Within.
    bDarkRampageActivate = false;
	BW_PlayerReplicationInfo(PlayerReplicationInfo).bDarkRampageActivate = false;
    DestroyDarkRampageHorns();
    ClientStopDarkRampageOverlay();
	StopDarkRampageAura();
	
	if (Pawn != None)
		BW_KFPawn(Pawn).SetDarkStarMovementBonus(false);

    // Stop the countdown.
    SetTimer(0.0, false);

    // Empty the Soul counter.
    BWPRI = BW_PlayerReplicationInfo(PlayerReplicationInfo);

    if (BWPRI != None)
    {
        BWPRI.DarkStarSoulCount = 0;
        BWPRI.NetUpdateTime = Level.TimeSeconds - 1;
    }

    NetUpdateTime = Level.TimeSeconds - 1;
}


//=============================================================================
// DARK RAMPAGE HORNS
//=============================================================================

function SpawnDarkRampageHorns()
{
    if (Role != ROLE_Authority || Pawn == None)
        return;

    if (DarkRampageHorns != None)
        return;

    DarkRampageHorns = Spawn(
        class'BW_WD002_KF.Weapon_RSDarkStar_Horns',
        Pawn,
        ,
        Pawn.Location,
        Pawn.Rotation
    );

    if (DarkRampageHorns != None)
    {
        Pawn.AttachToBone(DarkRampageHorns, 'CHR_Head');
    }
}

function DestroyDarkRampageHorns()
{
    if (Role != ROLE_Authority)
        return;

    if (DarkRampageHorns != None)
    {
        DarkRampageHorns.Destroy();
        DarkRampageHorns = None;
    }
}


//=============================================================================
// DARK RAMPAGE SCREEN OVERLAY
//=============================================================================

simulated function ClientStartDarkRampageOverlay()
{
    local Weapon_RSDarkStar_Main DarkStar;

	DarkStar = Weapon_RSDarkStar_Main(Pawn.Weapon);

	if (Pawn != None)
		BW_KFPawn(Pawn).SetDarkStarMovementBonus(true);

	if (DarkStar != None)
		DarkStar.StartDevilWithinWeaponGlow();
		
	if (MyHUD == None)
        return;

    if (DarkRampageRedOverlay == None)
    {
        DarkRampageRedOverlay = Spawn(
            class'BW_WD002_KF.Weapon_RSDarkStar_RedOverlay',
            self
        );

        if (DarkRampageRedOverlay == None)
            return;

        MyHUD.AddHudOverlay(DarkRampageRedOverlay);
    }

    DarkRampageRedOverlay.BeginFadeIn();
}

simulated function ClientStopDarkRampageOverlay()
{
    local Weapon_RSDarkStar_Main DarkStar;

	if (Pawn != None)
		BW_KFPawn(Pawn).SetDarkStarMovementBonus(false);

	if (Pawn != None)
	{
		DarkStar = Weapon_RSDarkStar_Main(Pawn.Weapon);

		if (DarkStar != None)
			DarkStar.StopDevilWithinWeaponGlow();
	}
	
	if (DarkRampageRedOverlay != None)
    {
        DarkRampageRedOverlay.BeginFadeOut();
        DarkRampageRedOverlay = None;
    }
}

function StartDarkRampageAura()
{
    if (Role != ROLE_Authority || Pawn == None)
        return;

    if (DarkRampageAura != None)
        return;

    DarkRampageAura = Spawn(
        class'BW_WD002_KF.Weapon_RSDarkStar_ImmolatingAura',
        Pawn
    );
}

function StopDarkRampageAura()
{
    if (Role != ROLE_Authority)
        return;

    if (DarkRampageAura != None)
    {
        DarkRampageAura.Destroy();
        DarkRampageAura = None;
    }
}


//=============================================================================
// HVC OVERHEAT SCREEN OVERLAY
//=============================================================================

simulated function ClientStartHVCOverheatOverlay()
{
    if (MyHUD == None)
        return;

    if (HVCOverheatOverlay == None)
    {
        HVCOverheatOverlay = Spawn(
            class'BW_WD004_KF.Weapon_HVCLightningGun_OverheatOverlay',
            self
        );

        if (HVCOverheatOverlay == None)
            return;

        MyHUD.AddHudOverlay(HVCOverheatOverlay);
    }

    HVCOverheatOverlay.BeginFadeIn();
}


//=============================================================================
// AUTOMATIC WD200 DOOR SELECTION
//=============================================================================

function ClientSelectWD200()
{
    local Weapon WD200;

    if (Pawn == None)
        return;

    WD200 = Weapon(Pawn.FindInventoryType(class'BW_WD000_KF.Tool_WD200_Main'));

    if (WD200 == None || Pawn.Weapon == WD200 || Pawn.PendingWeapon == WD200)
        return;

    Pawn.PendingWeapon = WD200;

    if (Pawn.Weapon != None)
        Pawn.Weapon.PutDown();
    else
        Pawn.ChangedWeapon();
}

simulated function ClientInstallWelderUseInteraction()
{
    local Interaction NewInteraction;

    if (bWelderUseInteractionInstalled)
        return;

    if (Player == None || Player.InteractionMaster == None)
        return;

    NewInteraction = Player.InteractionMaster.AddInteraction("BW_Muts_KF.BW_WelderUseInteraction", Player);

    if (NewInteraction != None)
        bWelderUseInteractionInstalled = true;
}

function ServerTrySelectWD200()
{
    local KFUseTrigger DoorTrigger;
    local Weapon WD200;

    if (Role < ROLE_Authority || Pawn == None)
        return;

    ForEach Pawn.TouchingActors(class'KFMod.KFUseTrigger', DoorTrigger)
    {
        WD200 = Weapon(Pawn.FindInventoryType(class'BW_WD000_KF.Tool_WD200_Main'));

        if (WD200 != None && Pawn.Weapon != WD200 && Pawn.PendingWeapon != WD200)
            ClientSelectWD200();

        return;
    }
}

function ShowMidGameMenu(bool bPause)
{
    if (HUDKillingFloor(MyHud).bDisplayInventory)
    {
        HUDKillingFloor(MyHud).HideInventory();
    }
    else
    {
        // Pause if not already paused.
        if (Level.Pauser == None && Level.NetMode == NM_StandAlone)
            SetPause(true);

        if (Level.NetMode != NM_DedicatedServer)
            StopForceFeedback();

        // Preserve demo playback behaviour.
        if (bDemoOwner)
            ClientOpenMenu(DemoMenuClass);
        else
            ClientOpenMenu("BW_Muts_KF.BW_KFInvasionLoginMenu");
    }
}

function SwitchToBestWeapon()
{
    if (!bAutoSwitchOnEmpty && Pawn != None && Pawn.Weapon != None)
        return;

    Super.SwitchToBestWeapon();
}


//=============================================================================
// WEAPON MODE MEMORY - SERVER UPDATE
//=============================================================================

function ServerSetWeaponModeMemory(byte NewMode)
{
    local BW_PlayerReplicationInfo BWPRI;

    if (Role != ROLE_Authority)
        return;

    if (NewMode > 2)
        NewMode = 0;

    BWPRI = BW_PlayerReplicationInfo(PlayerReplicationInfo);

    if (BWPRI != None)
    {
        BWPRI.WeaponModeMemory = NewMode;
        BWPRI.NetUpdateTime = Level.TimeSeconds - 1;
    }
}


//=============================================================================
// SLOT MEMORY - SERVER UPDATE
//=============================================================================

function ServerSetSlotMemory(string WeaponClassName, byte InventoryGroup)
{
    local BW_PlayerReplicationInfo BWPRI;

    if (Role != ROLE_Authority)
        return;

    if (WeaponClassName == "")
        return;

    InventoryGroup = Clamp(InventoryGroup, 1, 5);

    BWPRI = BW_PlayerReplicationInfo(PlayerReplicationInfo);

    if (BWPRI == None)
        return;

    BWPRI.SetSlotMemory(WeaponClassName, InventoryGroup);
    BWPRI.NetUpdateTime = Level.TimeSeconds - 1;
}


//=============================================================================

defaultproperties
{
    PlayerReplicationInfoClass=class'BW_Core_KF.BW_PlayerReplicationInfo'
	
	bEnableClassicBehindView=True
	MidGameMenuClass="BW_Muts_KF.BW_KFInvasionLoginMenu"
	
	ThirdPersonCameraMode=TPCM_FirstPerson

    ThirdPersonDistance=180.000000
    ThirdPersonHeight=12.000000
    ThirdPersonShoulderOffset=35.000000
    ThirdPersonCameraCollisionRadius=6.000000

    ThirdPersonTransitionTime=0.300000
	ThirdPersonTransitionInvisiblePercent=15.000000
	
	CameraPerspective=2
	
	
	// Preference Defaults
	bUseBWHands=True
	bAutoSwitchOnEmpty=False
	WeaponModeMemory=0
	SlotMemoryMode=0
	
	// Custom Controls
	bUseCustomControls=False
	CustomWeaponModeKey=0
	CustomMeleeFireKey=0
}