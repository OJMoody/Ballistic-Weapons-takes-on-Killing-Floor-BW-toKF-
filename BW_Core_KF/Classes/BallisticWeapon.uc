class BallisticWeapon extends KFWeapon
    abstract
	DependsOn(BUtil)
	HideDropDown
	CacheExempt
	Config(BW_Core_KF);

//=============================================================================
// ATELIER
//=============================================================================

var() bool bHasAtelier;

var bool bWeaponModeMemoryPending;
var bool bWeaponModeMemoryRestorePending;


//=============================================================================
// WEAPON CAMOS
//=============================================================================

var() bool bHasCamos;

var() int DefaultCamoWeight;

var() array<class> CamoClasses;
var() array<int> CamoWeights;

// 0 = Standard appearance
// 1+ = CamoClasses index + 1
var byte CurrentCamo;

var array<Material> OriginalFirstPersonSkins;
var array<Material> OriginalThirdPersonSkins;
var array<Material> OriginalAltThirdPersonSkins;

var Actor CamoCachedThirdPersonActor;
var Actor CamoCachedAltThirdPersonActor;

var bool bCamoFirstPersonSkinsCached;
var bool bCamoMaterialsReady;

var bool bCamoRestoredFromPickup;
var byte PendingPickupCamo;


//=============================================================================
// FIRE MODES
//=============================================================================

struct WeaponModeType
{
	var() string ModeName;
	var() bool bUnavailable;
	var() string ModeID;
	var() float Value;
	var() int RecoilParamsIndex;
	var() int AimParamsIndex;
};

var() array<WeaponModeType> WeaponModes;
var() travel byte CurrentWeaponMode;

var byte PendingMode;

var bool bAltLoaded;
var() byte AltLoadedWeaponMode;
var() byte AltLoadedReturnWeaponMode;

var() bool bAltLoadEnabled;
var() name AltLoadAnimation;
var bool bAltLoadPlaying;

var() name AltFireAnimation;
var bool bAltFirePlaying;

var() Material BWSleeveTexture;
var() Material InvisibleSleeveTexture;

var() bool bShowAltAmmoChamber;

var() Texture AmmoIcon;
var() Texture ReserveAmmoIcon;
var() Texture AltAmmoIcon;

var() bool bIgnoreFlashlightToggle;

//=============================================================================
// MELEE
//=============================================================================

enum EMeleeState
{
	MS_None, 				// Default.
	MS_Pending, 			// Melee held while weapon is busy.
	MS_Held,				// Melee held and charging.
	MS_Strike,				// Melee attack is being performed.
	MS_StrikePending 		// Melee held again during a strike.
};

var protected BallisticMeleeFire MeleeFireMode;

var EMeleeState MeleeState;
var float MeleeInterval, MeleeHoldTime;
var float MeleeFatigue;

var() name MeleeFireAnim;
var() name MeleePrepAnim;

var byte MeleeTPAnimState;
var byte MeleeTPAnimCount;
var byte LastMeleeTPAnimCount;

var() class<BallisticMeleeFire> MeleeFireClass;

var byte ActiveMeleeFireMode;

//=============================================================================
// Grenades
//=============================================================================

var byte GrenadeTPFireMode;

//=============================================================================
// SIGHTS
//=============================================================================

var Actor SightFX;
var() class<Actor> SightFXClass;
var() name SightFXBone;

var Actor LeftSightFX;
var() class<Actor> LeftSightFXClass;
var() name LeftSightFXBone;

var() name SightHipAnim;
var() name SightIronsAnim;

var bool bBWThirdPersonCamera;
var vector BWThirdPersonAimPoint;
var bool bBWThirdPersonAimPointValid;
var() vector SightOffset;
var float SightOffsetAlpha;
var() rotator SightRotation;


//=============================================================================
// RELOAD
//=============================================================================

var bool bBallisticReload;
var() bool bShovelLoadPrimary;
var() bool bShovelLoadSecondary;

var() bool bShovelLoadEmptyStart;
var() bool bShovelLoadEmptyLoop;
var() bool bShovelLoadEmptyEnd;

var() name ShovelReloadStartAnimation;
var() name ShovelReloadLoopAnimation;
var() name ShovelReloadEndAnimation;

var() name ShovelReloadEmptyStartAnimation;
var() name ShovelReloadEmptyLoopAnimation;
var() name ShovelReloadEmptyEndAnimation;

var bool bShovelReload;
var bool bShovelReloadCancelRequested;
var bool bShovelReloadEndRequested;
var bool bShovelReloadStopRequested;
var bool bShovelReloadEmpty;
var bool bShovelReloadLooping;
var bool bShovelReloadEmptyStart;
var int ShovelReloadNormalCapacity;

var byte ShovelReloadMode;
var bool bPuttingDown;
var bool bReloadCancelRequested;
var bool bReloadResumePending;
var bool bBallisticClipOut;
var bool bBallisticAltReload;
var bool bAltReloadResumePending;

var bool bReloadResumePlaying;

var bool bBallisticReloadClipIn;
var bool bDualReloadAfterSightHip;
var byte BallisticReloadStage;

var int CurrentShovelLoadAmount;
var int AltAmmoLoaded;

var bool bSuppressStartFireReloadInterrupt;

var bool bReloadPending;

var() bool bShowAmmoAsRounds;
var bool bSkipPutAwaySound;

var() bool bPlusOne;

var float ShovelReloadFireBlockTime;

var() bool bAutoAltReloadOnEmpty;


//=============================================================================
// VENTING
//=============================================================================

var bool bIsVenting;


//=============================================================================
// WEAPON INERTIA
//=============================================================================

var() bool bWeaponInertiaEnabled;

var() float WeaponInertiaLookTime;
var() float WeaponInertiaMoveScale;
var() float WeaponInertiaMoveRollScale;

var() float WeaponInertiaMaxYaw;
var() float WeaponInertiaMaxPitch;
var() float WeaponInertiaMaxRoll;
var() float WeaponInertiaMaxMoveOffset;

var() float WeaponInertiaSpringStrength;
var() float WeaponInertiaSpringDamping;

var() float WeaponInertiaADSScale;

var float WeaponInertiaLastUpdateTime;
var rotator WeaponInertiaLastViewRotation;
var bool bWeaponInertiaInitialized;

var float WeaponInertiaYaw;
var float WeaponInertiaPitch;
var float WeaponInertiaRoll;

var float WeaponInertiaYawVelocity;
var float WeaponInertiaPitchVelocity;
var float WeaponInertiaRollVelocity;

var vector WeaponInertiaWorldOffset;

var float WeaponInertiaMoveX;
var float WeaponInertiaMoveY;

var float WeaponInertiaMoveXVelocity;
var float WeaponInertiaMoveYVelocity;

var rotator WeaponInertiaRotation;
var() name WeaponInertiaPivotBone;


//=============================================================================
// SHARED LASER
//=============================================================================

var() bool bHasLaser;
var bool bLaserOn;
var bool bLaserToggleInProgress;

var() name LaserToggleAnim;
var name LaserToggleActiveAnim;

var() Sound LaserOnSound;
var() Sound LaserOffSound;

// Weapon-specific battery proxy
var() class<Actor> LaserBatteryClass;

var bool bPendingLaserToggle;
var bool bSilentLaserOff;

//=============================================================================
// Dual Weapons
//=============================================================================

var() name FlashBoneLeft;
var() name FlashBoneRight;
var() name AltFlashBoneRight;
var() name AltFlashBoneLeft;
var() name FireAnimLeft;
var() name FireAnimRight;
var() name SightFireAnimLeft;
var() name SightFireAnimRight;

var() name AltFireAnimLeft;
var() name AltFireAnimRight;
var() name AltSightFireAnimLeft;
var() name AltSightFireAnimRight;

var Actor AltThirdPersonActor;

var() name DualFireLeftBone;
var() name DualFireRightBone;

var bool bDualFireLeftPlaying;
var bool bDualFireRightPlaying;

const DualFireLeftChannel=1;
const DualFireRightChannel=2;


//=============================================================================
// RELOAD ANIMATION
//=============================================================================

var() name WeaponReloadFinishAnimation;
var() name WeaponReloadResumeAnimation;
var() name WeaponReloadResumeAnimation2;

var() name WeaponReloadAltAnimation;
var() name WeaponReloadAltResumeAnimation;

//=============================================================================
// RELOAD NOTIFIER SOUNDS
//=============================================================================

struct SoundInfo
{
    var() sound Sound;
    var() float Volume;
    var() float Radius;
    var() ESoundSlot Slot;
    var() float Pitch;
    var() bool bAtten;
};

var() BUtil.FullSound ClipOutSound;
var() BUtil.FullSound ClipInSound;
var() BUtil.FullSound ClipHitSound;
var() BUtil.FullSound SlideInSound;
var() BUtil.FullSound SlideOutSound;
var() BUtil.FullSound CockSound;
var() BUtil.FullSound HandSound;

var() BUtil.FullSound ClipOutAltSound;
var() BUtil.FullSound ClipInAltSound;

var() BUtil.FullSound ShovelStartSound;
var() BUtil.FullSound ShovelLoopSound;
var() BUtil.FullSound ShovelEndSound;

var() BUtil.FullSound PutAwaySound;
var() BUtil.FullSound PulloutSound;

var() BUtil.FullSound ClipInLargeSound;
var() BUtil.FullSound ShellAltInSound;

//=============================================================================
// SCOPES
//=============================================================================

var() bool bScoped;

var() Material ScopeMaskMaterial;
var() Material ScopeFallbackMaterial;
var() Material ScopeTextureOverlay;

var() int ScopeLensMaterialID;

var() float ScopePortalFOV;
var() float ScopePortalFOVHigh;

var() float ScopeZoomedDisplayFOV;
var() float ScopeZoomedDisplayFOVHigh;

var() vector ScopeViewOffset;
var() vector ScopeViewOffsetHigh;

var() int ScopeTextureSize;
var() int ScopeTextureSizeHigh;

var ScriptedTexture ScopeScriptedTexture;
var Combiner ScopeScriptedCombiner;
var Shader ScopeScriptedShader;


//=============================================================================
// Hud Elements
//=============================================================================

var() Texture HUDChargeIcon;
var() Texture HUDWeaponBatteryIcon;
var bool bShowHUDWeaponBattery;
var int HUDWeaponBatteryValue;

var() Texture HUDWeaponHeatIcon;
var bool bShowHUDWeaponHeat;
var int HUDWeaponHeatValue;

var() Texture HUDDarkSoulIcon;


//=============================================================================
// BRASS
//=============================================================================

struct FPBrassEntry
{
    var Actor BrassActor;
    var float KillTime;
    var Vector WorldOffsetCorrection;
};

var array<FPBrassEntry> FPBrassList;
var() float FPBrassScale;

replication
{
    reliable if (Role < ROLE_Authority)
		ServerMeleeHold, ServerMeleeRelease, ServerMeleeQueue, ServerMeleeQueueCancel, ServerCancelMeleeHold, ServerSwitchWeaponMode, ServerClipIn, ServerReloadAnimationFinished, ServerShovelShellIn, ServerBeginShovelReload, ServerCancelShovelReload, ServerSetAltLoaded, ServerToggleLaser, ServerSetLaserOff, ServerReloadAlt, ServerRestoreWeaponModeMemory, ServerRestoreSessionWeaponModeMemory, ServerSetCamo, ServerStartVenting, ServerStopVenting, ServerBeginLaserToggle, ServerEndLaserToggle;

	reliable if (Role == ROLE_Authority)
		ClientSwitchWeaponMode, ClientSaveWeaponModeMemory, ClientPlayShovelReloadAnimation, ClientPlayAltReloadAnimation, ClientPlayFireAnimation, ClientBeginShovelReload, MeleeTPAnimState, MeleeTPAnimCount, AltAmmoLoaded, ClientSetAltLoaded, bLaserOn, GrenadeTPFireMode, bBallisticAltReload, CurrentCamo, bIsVenting;
}

simulated function SetupDualFireAnimationChannels()
{
	if (!bDualWeapon)
		return;

	AnimBlendParams(DualFireLeftChannel, 0.0, 0.0, 0.0, DualFireLeftBone);
	AnimBlendParams(DualFireRightChannel, 0.0, 0.0, 0.0, DualFireRightBone);
}

simulated function PlayFireAnimation(name AnimName, float AnimRate, float TweenTime, int Channel)
{
    if (AnimName == '' || !HasAnim(AnimName))
        return;

    if (Role == ROLE_Authority)
    {
        ClientPlayFireAnimation(AnimName, AnimRate, TweenTime, Channel);
    }

    PlayFireAnimationLocal(AnimName, AnimRate, TweenTime, Channel);
}

simulated function ClientPlayFireAnimation(name AnimName, float AnimRate, float TweenTime, int Channel)
{
	PlayFireAnimationLocal(AnimName, AnimRate, TweenTime, Channel);
}

simulated function PlayFireAnimationLocal(name AnimName, float AnimRate, float TweenTime, int Channel)
{
    if (AnimName == '' || !HasAnim(AnimName))
    {
        return;
    }

    if (Channel == DualFireLeftChannel)
    {
        bDualFireLeftPlaying = true;
        AnimBlendParams(DualFireLeftChannel, 1.0, 0.0, 0.0, DualFireLeftBone);
    }
    else if (Channel == DualFireRightChannel)
    {
        bDualFireRightPlaying = true;
        AnimBlendParams(DualFireRightChannel, 1.0, 0.0, 0.0, DualFireRightBone);
    }

    PlayAnim(AnimName, AnimRate, TweenTime, Channel);
}

simulated function PlayDualFireAnimation(bool bLeft)
{
	local name AnimName;
	local BallisticInstantFire BIF;
	local float AnimRate;
	local int Channel;

	if (!bDualWeapon)
		return;

	if (bLeft)
	{
		if (bAimingRifle)
			AnimName = GetDualSightFireAnim(true);
		else
			AnimName = GetDualFireAnim(true);

		Channel = DualFireLeftChannel;
	}
	else
	{
		if (bAimingRifle)
			AnimName = GetDualSightFireAnim(false);
		else
			AnimName = GetDualFireAnim(false);

		Channel = DualFireRightChannel;
	}

	if (AnimName == '' || !HasAnim(AnimName))
		return;

	AnimRate = 1.0;

	if (FireMode[0] != None)
	{
		BIF = BallisticInstantFire(FireMode[0]);

		if (BIF != None)
			AnimRate = BIF.FireAnimRate;
	}

	PlayFireAnimation(AnimName, AnimRate, 0.0, Channel);
}

simulated function ResetDualFireAnimationChannels()
{
	bDualFireLeftPlaying = false;
	bDualFireRightPlaying = false;
}


//=============================================================================
// WEAPON CAMOS
//=============================================================================

function ServerSetCamo(byte NewCamoIndex, bool bRandom)
{
    if (Role != ROLE_Authority || !bHasCamos)
        return;

    if (bRandom)
    {
        SelectRandomCamo();
    }
    else
    {
        if (NewCamoIndex >= CamoClasses.Length)
            return;

        if (NewCamoIndex > 0 && CamoClasses[NewCamoIndex] == None)
			return;

        CurrentCamo = NewCamoIndex;
    }
    ApplyCamoMaterials();
}

function SelectRandomCamo()
{
    local int i;
    local int TotalWeight;
    local int RandomWeight;
    local int EntryWeight;
    local int DefaultWeight;

    if (!bHasCamos || CamoClasses.Length == 0)
    {
        CurrentCamo = 0;
        return;
    }

    DefaultWeight = Max(0, DefaultCamoWeight);
    TotalWeight = DefaultWeight;

    for (i = 1; i < CamoClasses.Length; i++)
    {
        if (CamoClasses[i] == None)
            continue;

        EntryWeight = 0;

        if (i < CamoWeights.Length)
            EntryWeight = CamoWeights[i];

        if (EntryWeight > 0)
            TotalWeight += EntryWeight;
    }

    if (TotalWeight <= 0)
    {
        CurrentCamo = 0;
        return;
    }

    RandomWeight = Rand(TotalWeight);

    if (RandomWeight < DefaultWeight)
    {
        CurrentCamo = 0;
        return;
    }

    RandomWeight -= DefaultWeight;

    for (i = 1; i < CamoClasses.Length; i++)
    {
        if (CamoClasses[i] == None)
            continue;

        EntryWeight = 0;

        if (i < CamoWeights.Length)
            EntryWeight = CamoWeights[i];

        if (EntryWeight <= 0)
            continue;

        if (RandomWeight < EntryWeight)
        {
            CurrentCamo = i;
            return;
        }

        RandomWeight -= EntryWeight;
    }

    CurrentCamo = 0;
}

simulated function class<BW_Camo> GetCurrentCamoClass()
{
    if (!bHasCamos)
        return None;

    if (CurrentCamo < 0 || CurrentCamo >= CamoClasses.Length)
        return None;

    return class<BW_Camo>(CamoClasses[CurrentCamo]);
}


//=============================================================================
// CAMO MATERIAL APPLICATION
//=============================================================================

simulated function ApplyCamoToActor(Actor Target, class<BW_Camo> CamoClass)
{
    local int i;
    local int MaterialIndex;
    local Material CamoMaterial;

    if (Target == None || CamoClass == None)
        return;

    for (i = 0; i < CamoClass.default.ThirdPersonMaterials.Length; i++)
    {
        MaterialIndex = CamoClass.default.ThirdPersonMaterials[i].MaterialIndex;

        if (MaterialIndex < 0)
            continue;

        if (MaterialIndex >= Target.Skins.Length)
            Target.Skins.Length = MaterialIndex + 1;

        if (CamoClass.default.ThirdPersonMaterials[i].MaterialReference == "")
            continue;

        CamoMaterial = Material(DynamicLoadObject(
            CamoClass.default.ThirdPersonMaterials[i].MaterialReference,
            class'Material',
            true
        ));

        if (CamoMaterial == None)
            continue;

        Target.Skins[MaterialIndex] = CamoMaterial;
    }
}

simulated function CacheCamoMaterials()
{
    if (!bCamoFirstPersonSkinsCached)
    {
        OriginalFirstPersonSkins = Skins;
        bCamoFirstPersonSkinsCached = true;
    }

    if (ThirdPersonActor != None &&
        CamoCachedThirdPersonActor != ThirdPersonActor)
    {
        OriginalThirdPersonSkins = ThirdPersonActor.Skins;
        CamoCachedThirdPersonActor = ThirdPersonActor;
    }

    if (AltThirdPersonActor != None &&
        CamoCachedAltThirdPersonActor != AltThirdPersonActor)
    {
        OriginalAltThirdPersonSkins = AltThirdPersonActor.Skins;
        CamoCachedAltThirdPersonActor = AltThirdPersonActor;
    }
}

simulated function RestoreCamoMaterials()
{
    local int i;

    if (bCamoFirstPersonSkinsCached)
    {
        // Restore original weapon materials, preserving hand slots 0 and 1.
        for (i = 2; i < OriginalFirstPersonSkins.Length; i++)
        {
            if (i < Skins.Length)
                Skins[i] = OriginalFirstPersonSkins[i];
        }

        // Clear additional camo slots, never touching hand slots 0 and 1.
        for (i = Max(2, OriginalFirstPersonSkins.Length); i < Skins.Length; i++)
            Skins[i] = None;
    }

    if (ThirdPersonActor != None &&
        CamoCachedThirdPersonActor == ThirdPersonActor)
    {
        ThirdPersonActor.Skins = OriginalThirdPersonSkins;
    }

    if (AltThirdPersonActor != None &&
        CamoCachedAltThirdPersonActor == AltThirdPersonActor)
    {
        AltThirdPersonActor.Skins = OriginalAltThirdPersonSkins;
    }
}

simulated function ApplyCamoMaterials()
{
    local int i;
    local int MaterialIndex;
    local Material CamoMaterial;
    local class<BW_Camo> CamoClass;


    if (!bHasCamos || !bCamoMaterialsReady)
        return;

    if (Level.NetMode == NM_DedicatedServer)
        return;

    CacheCamoMaterials();
    RestoreCamoMaterials();

    CamoClass = GetCurrentCamoClass();

    if (CamoClass == None)
        return;

    // First-person weapon materials
    for (i = 0; i < CamoClass.default.FirstPersonMaterials.Length; i++)
    {
        MaterialIndex = CamoClass.default.FirstPersonMaterials[i].MaterialIndex;
		
		// Material slots 0 and 1 are reserved for hands.
		if (MaterialIndex < 2)
			continue;

        if (MaterialIndex < 0)
            continue;

        if (MaterialIndex >= Skins.Length)
            Skins.Length = MaterialIndex + 1;

        CamoMaterial = Material(DynamicLoadObject(
            CamoClass.default.FirstPersonMaterials[i].MaterialReference,
            class'Material',
            true
        ));

        if (CamoMaterial == None)
            continue;

        Skins[MaterialIndex] = CamoMaterial;
    }

    ApplyCamoToActor(ThirdPersonActor, CamoClass);
    ApplyCamoToActor(AltThirdPersonActor, CamoClass);
}

function RestorePickupCamo(byte SavedCamo)
{
    if (Role != ROLE_Authority || !bHasCamos)
        return;

    if (SavedCamo >= CamoClasses.Length)
        return;

    if (SavedCamo > 0 && CamoClasses[SavedCamo] == None)
        return;

    CurrentCamo = SavedCamo;
    ApplyCamoMaterials();
}

simulated event PostBeginPlay()
{
    bHasScope = bScoped;

    Super.PostBeginPlay();

    if (bScoped)
    {
        // Read the player's actual saved scope-detail setting.
        KFScopeDetail = class'KFMod.KFWeapon'.default.KFScopeDetail;

        // Promote standard model scope to high detail.
        if (KFScopeDetail == KF_ModelScope)
            KFScopeDetail = KF_ModelScopeHigh;

        if (Level.NetMode != NM_DedicatedServer)
        {
            InitializeScope();
            AdjustIngameScope();
        }
    }

    SetupDualFireAnimationChannels();

    //=========================================================================
    // FIRE MODES
    //=========================================================================

    if (FireMode[0] != None)
    {
        FireMode[0].Weapon = self;
        FireMode[0].Instigator = Instigator;
    }

    if (FireMode[1] != None)
    {
        FireMode[1].Weapon = self;
        FireMode[1].Instigator = Instigator;
    }

    //=========================================================================
    // MELEE FIRE MODE
    //=========================================================================

    if (MeleeFireClass != None)
    {
        MeleeFireMode = new MeleeFireClass;
        MeleeFireMode.ThisModeNum = 2;
        MeleeFireMode.Weapon = self;
        MeleeFireMode.Instigator = Instigator;
        MeleeFireMode.Level = Level;
        MeleeFireMode.Owner = self;

        MeleeFireMode.FireAnim = MeleeFireAnim;
        MeleeFireMode.PreFireAnim = MeleePrepAnim;
    }
}

simulated event PostNetReceive()
{
    Super.PostNetReceive();
	
	ApplyCamoMaterials();
	
    //=============================================================================
    // LASER STATE
    //=============================================================================

    if (bHasLaser && bLaserOn != default.bLaserOn)
    {
        default.bLaserOn = bLaserOn;
        ClientSwitchLaser();
    }

    //=============================================================================
    // MELEE / GRENADE THIRD-PERSON ANIMATION
    //=============================================================================

    if (MeleeTPAnimCount != LastMeleeTPAnimCount)
    {
        LastMeleeTPAnimCount = MeleeTPAnimCount;

        if (MeleeTPAnimState == 1)
            PlayThirdPersonMeleePrep();
        else if (MeleeTPAnimState == 2)
            PlayThirdPersonMeleeFire();
        else if (MeleeTPAnimState == 3)
            PlayThirdPersonGrenadePrep(GrenadeTPFireMode);
        else if (MeleeTPAnimState == 4)
            PlayThirdPersonGrenadeThrow(GrenadeTPFireMode);
        else if (MeleeTPAnimState == 5)
            CancelThirdPersonGrenade();
    }
}

simulated function name GetDualFireAnim(bool bLeft)
{
	if (bLeft)
		return FireAnimLeft;

	return FireAnimRight;
}

simulated function name GetDualSightFireAnim(bool bLeft)
{
	if (bLeft)
		return SightFireAnimLeft;

	return SightFireAnimRight;
}

simulated function name GetDualAltFireAnim(bool bLeft)
{
    if (bLeft)
        return AltFireAnimLeft;

    return AltFireAnimRight;
}

simulated function name GetDualAltSightFireAnim(bool bLeft)
{
    if (bLeft)
        return AltSightFireAnimLeft;

    return AltSightFireAnimRight;
}

simulated function ZoomIn(bool bAnimateTransition)
{
    local KFPlayerController KFPC;

    if (bReloadResumePlaying || bBallisticAltReload)
        return;

    if (bScoped)
        AdjustIngameScope();

    if (bScoped && (KFScopeDetail == KF_ModelScope || KFScopeDetail == KF_ModelScopeHigh))
    {
        if (ClientState != WS_PutDown && ClientState != WS_BringUp)
        {
            Super(BaseKFWeapon).ZoomIn(bAnimateTransition);

            bAimingRifle = True;

            if (KFHumanPawn(Instigator) != None)
                KFHumanPawn(Instigator).SetAiming(True);

            KFPC = KFPlayerController(Instigator.Controller);

            if (Level.NetMode != NM_DedicatedServer && KFPC != None && AimInSound != None)
                PlayOwnedSound(AimInSound, SLOT_Misc,,,,, false);

            if (bBWThirdPersonCamera && Level.NetMode != NM_DedicatedServer && KFPC != None)
                KFPC.TransitionFOV(PlayerIronSightFOV, ZoomTime);
        }

        return;
    }

    Super.ZoomIn(bAnimateTransition);
}

simulated function float GetHUDCharge()
{
    return -1.0;
}

simulated function float GetHUDWeaponBattery()
{
    return -1.0;
}

simulated final static function Font GetFontSizeIndex(Canvas C, int FontSize)
{
    if (C.ClipX >= 512)
        FontSize++;

    if (C.ClipX >= 640)
        FontSize++;

    if (C.ClipX >= 800)
        FontSize++;

    if (C.ClipX >= 1024)
        FontSize++;

    if (C.ClipX >= 1280)
        FontSize++;

    if (C.ClipX >= 1600)
        FontSize++;

    return class'HudBase'.static.LoadFontStatic(Clamp(8 - FontSize, 0, 8));
}


//------------------------------------------------------------------------------
// HandleSleeveSwapping() - This function will handle sleeve swapping for
//	weapons depending on which player the person who picked the weapon up is.
//------------------------------------------------------------------------------

simulated function HandleSleeveSwapping()
{
    local XPawn XP;
    local class<KFSpeciesType> KFSpecies;
    local BW_PlayerReplicationInfo BWPRI;
    local bool bUseHands;

    if (!Instigator.IsHumanControlled() || !Instigator.IsLocallyControlled())
        return;

    XP = XPawn(Instigator);

    if (XP == None)
        return;

    BWPRI = BW_PlayerReplicationInfo(Instigator.PlayerReplicationInfo);

    if (BWPRI != None)
        bUseHands = BWPRI.bUseBWHands;

    Skins[0] = InvisibleSleeveTexture;
    Skins[1] = InvisibleSleeveTexture;

    if (bUseHands)
    {
        SleeveNum = 0;
        Skins[0] = BWSleeveTexture;
    }
    else
    {
        SleeveNum = 1;

        KFSpecies = class<KFSpeciesType>(XP.Species);

        if (KFSpecies != None)
            Skins[1] = KFSpecies.default.SleeveTexture;
    }
}


//=============================================================================
// BRASS
//=============================================================================

simulated function DrawFPBrass(Canvas Canvas)
{
    local int i;
    local PlayerController PC;
    local float BrassFOV;
    local float TransitionAlpha;
    local vector OriginalLocation;
    local vector RenderLocation;
	local float OriginalDrawScale;

    if (FPBrassList.Length == 0 || Instigator == None)
        return;

    PC = PlayerController(Instigator.Controller);

    if (PC == None)
        return;

    // Select the appropriate FOV for the current weapon view.
    BrassFOV = PC.DesiredFOV;
	
    bDrawingFirstPerson = true;

    for (i = FPBrassList.Length - 1; i >= 0; i--)
    {
        if (FPBrassList[i].BrassActor == None)
        {
            FPBrassList.Remove(i, 1);
            continue;
        }

        OriginalLocation = FPBrassList[i].BrassActor.Location;

        // Progressively apply the world-position correction.
        TransitionAlpha = 1.0 - (
            (FPBrassList[i].KillTime - Level.TimeSeconds) / 0.35
        );

        TransitionAlpha = FClamp(TransitionAlpha, 0.0, 1.0);

        RenderLocation = OriginalLocation
            - (FPBrassList[i].WorldOffsetCorrection * TransitionAlpha);

        // Temporarily position the casing for first-person rendering.
		OriginalDrawScale = FPBrassList[i].BrassActor.DrawScale;
        FPBrassList[i].BrassActor.SetLocation(RenderLocation);

        Canvas.DrawActor(
            FPBrassList[i].BrassActor,
            false,
            false,
            BrassFOV
        );

        if (FPBrassList[i].KillTime <= Level.TimeSeconds)
        {
            // Keep the final corrected position for world rendering.
            FPBrassList[i].BrassActor.bHidden = false;
            FPBrassList.Remove(i, 1);
        }
        else
        {
            // Restore the physical position until the next frame.
            FPBrassList[i].BrassActor.SetLocation(OriginalLocation);
        }
    }

    bDrawingFirstPerson = false;
}

simulated function BallisticInstantFire GetBallisticFireMode(byte Mode)
{
    if (Mode > 1)
        return None;

    return BallisticInstantFire(FireMode[Mode]);
}

simulated function Notify_EjectBrass()
{
    local BallisticInstantFire BIF;
    local BallisticShotgunFire BSF;

    BIF = BallisticInstantFire(FireMode[0]);

    if (BIF != None)
    {
        BIF.EjectBrass();
        return;
    }

    BSF = BallisticShotgunFire(FireMode[0]);

    if (BSF != None)
        BSF.EjectBrass();
}


//=============================================================================
// FIRE MODE SWITCHING
//=============================================================================

exec simulated function SwitchWeaponMode(optional byte ModeNum)
{
	if (ModeNum == 0)
		ServerSwitchWeaponMode(255);
	else
		ServerSwitchWeaponMode(ModeNum - 1);
}

simulated function int GetAltAmmoChamber()
{
    return AltAmmoLoaded;
}

simulated function SetAltLoaded()
{
    bAltLoaded = true;

    if (AltLoadedWeaponMode < WeaponModes.Length)
        SetWeaponModeDirect(AltLoadedWeaponMode);

    if (Role < ROLE_Authority)
        ServerSetAltLoaded();
}

function ServerSetAltLoaded()
{
    bAltLoaded = true;

    if (AltLoadedWeaponMode < WeaponModes.Length)
        SetWeaponModeDirect(AltLoadedWeaponMode);

    ClientSetAltLoaded();
    NetUpdateTime = Level.TimeSeconds - 1;
}

simulated function ClientSetAltLoaded()
{
    bAltLoaded = true;

    if (AltLoadedWeaponMode < WeaponModes.Length)
        SetWeaponModeDirect(AltLoadedWeaponMode);
}

simulated function ClearAltLoaded()
{
    bAltLoaded = false;

    if (AltLoadedReturnWeaponMode < WeaponModes.Length)
        SetWeaponModeDirect(AltLoadedReturnWeaponMode);
}

simulated function bool StartAltLoad()
{
    if (!bAltLoadEnabled || bAltLoaded || bAltLoadPlaying || bAltFirePlaying)
        return false;

    if (AmmoAmount(1) < 1)
        return false;

    if (ClientState == WS_BringUp)
        return false;

    if (bIsReloading || bBallisticReload || bBallisticReloadClipIn || bShovelReload)
        return false;

    bAltLoadPlaying = true;

    if (AltLoadAnimation != '')
    {
        PlayAnim(AltLoadAnimation, 1.0, 0.0);
        return true;
    }

    bAltLoadPlaying = false;
    return false;
}

simulated function ConsumeAltLoaded()
{
    if (!bAltLoaded)
        return;

    bAltLoaded = false;

    if (AltLoadedReturnWeaponMode < WeaponModes.Length)
        SetWeaponModeDirect(AltLoadedReturnWeaponMode);
}

//-----------------------------------------------------------------------------
// SERVER SWITCH WEAPON MODE
//-----------------------------------------------------------------------------

function ServerSwitchWeaponMode(byte NewMode)
{
    local int StartMode;
    local BW_PlayerReplicationInfo BWPRI;

    if (bAltLoaded)
        return;

    if (WeaponModes.Length == 0)
        return;

    if (NewMode == 255)
        NewMode = CurrentWeaponMode + 1;

    StartMode = NewMode;

    while (NewMode != CurrentWeaponMode && (NewMode >= WeaponModes.Length || WeaponModes[NewMode].bUnavailable))
    {
        if (NewMode >= WeaponModes.Length)
            NewMode = 0;
        else
            NewMode++;

        if (NewMode == StartMode)
            return;
    }

    if (NewMode >= WeaponModes.Length)
        NewMode = 0;

    if (!WeaponModes[NewMode].bUnavailable)
    {
        CommonSwitchWeaponMode(NewMode);

        if (Instigator != None)
        {
            BWPRI = BW_PlayerReplicationInfo(Instigator.PlayerReplicationInfo);

            if (BWPRI != None && IsWeaponModeMemoryEligible(NewMode) && WeaponModes[NewMode].ModeID != "")
                BWPRI.SetWeaponModeMemory(string(Class.Name), WeaponModes[NewMode].ModeID);
        }

        ClientSwitchWeaponMode(CurrentWeaponMode);

        if (IsWeaponModeMemoryEligible(NewMode) && WeaponModes[NewMode].ModeID != "")
            ClientSaveWeaponModeMemory();

        NetUpdateTime = Level.TimeSeconds - 1;
    }
}

simulated function string GetCurrentWeaponModeName()
{
	if (WeaponModes.Length == 0)
		return "";

	if (CurrentWeaponMode >= WeaponModes.Length)
		return "";

	if (WeaponModes[CurrentWeaponMode].bUnavailable && !bAltLoaded)
		return "";

	return WeaponModes[CurrentWeaponMode].ModeName;
}

//-----------------------------------------------------------------------------
// WEAPON MODE MEMORY
//-----------------------------------------------------------------------------

simulated function bool IsWeaponModeMemoryEligible(byte ModeNum)
{
    if (ModeNum >= WeaponModes.Length)
        return false;

    return !WeaponModes[ModeNum].bUnavailable;
}


//-----------------------------------------------------------------------------
// WEAPON MODE MEMORY - FIND MODE
//-----------------------------------------------------------------------------

simulated function int FindWeaponModeByID(string ModeID)
{
    local int i;

    if (ModeID == "")
        return -1;

    for (i = 0; i < WeaponModes.Length; i++)
    {
        if (WeaponModes[i].ModeID ~= ModeID
            && IsWeaponModeMemoryEligible(i))
        {
            return i;
        }
    }

    return -1;
}

//-----------------------------------------------------------------------------
// WEAPON MODE MEMORY - RESTORE
//-----------------------------------------------------------------------------

simulated function RestoreWeaponModeMemory()
{
    local BW_PlayerReplicationInfo BWPRI;
    local string ModeID;
    local int ModeNum;

    if (Instigator == None || Instigator.Controller == None)
        return;

    BWPRI = BW_PlayerReplicationInfo(Instigator.PlayerReplicationInfo);

    if (BWPRI == None || BWPRI.WeaponModeMemory == 0)
        return;

    // Session memory is stored on the server's PRI.
    if (BWPRI.WeaponModeMemory == 1)
    {
        if (Role != ROLE_Authority)
            return;

        if (!BWPRI.GetWeaponModeMemory(string(Class.Name), ModeID))
            return;
    }
    else
        return;

    ModeNum = FindWeaponModeByID(ModeID);

    if (ModeNum >= 0 && ModeNum != CurrentWeaponMode)
        CommonSwitchWeaponMode(ModeNum);
}

function ApplySavedWeaponModeMemory(string ModeID)
{
    local int ModeNum;

    ModeNum = FindWeaponModeByID(ModeID);

    if (ModeNum < 0 || ModeNum == CurrentWeaponMode)
        return;

    CommonSwitchWeaponMode(ModeNum);
    ClientSwitchWeaponMode(CurrentWeaponMode);

    NetUpdateTime = Level.TimeSeconds - 1;
}

function ServerRestoreWeaponModeMemory(string ModeID)
{
    if (Role != ROLE_Authority || Instigator == None || Instigator.Weapon != self)
        return;

    ApplySavedWeaponModeMemory(ModeID);
}

function ServerRestoreSessionWeaponModeMemory()
{
    local BW_PlayerReplicationInfo BWPRI;
    local string ModeID;

    if (Role != ROLE_Authority || Instigator == None || Instigator.Weapon != self)
        return;

    BWPRI = BW_PlayerReplicationInfo(Instigator.PlayerReplicationInfo);

    if (BWPRI == None || !BWPRI.GetWeaponModeMemory(string(Class.Name), ModeID))
        return;

    ApplySavedWeaponModeMemory(ModeID);
}

//-----------------------------------------------------------------------------
// CLIENT SWITCH WEAPON MODE
//-----------------------------------------------------------------------------

simulated function ClientSwitchWeaponMode(byte NewMode)
{
    if (NewMode >= WeaponModes.Length)
        return;

    CurrentWeaponMode = NewMode;

    if (FireMode[0] != None)
    {
        if (BallisticInstantFire(FireMode[0]) != None)
            BallisticInstantFire(FireMode[0]).SwitchWeaponMode(CurrentWeaponMode);
        else if (BallisticShotgunFire(FireMode[0]) != None)
            BallisticShotgunFire(FireMode[0]).SwitchWeaponMode(CurrentWeaponMode);
    }

    CheckBurstMode();
}

simulated function ClientSaveWeaponModeMemory()
{
    bWeaponModeMemoryPending = true;
}


//-----------------------------------------------------------------------------
// COMMON SWITCH WEAPON MODE
//-----------------------------------------------------------------------------

simulated function CommonSwitchWeaponMode(byte NewMode)
{
    local BallisticInstantFire BIF;
    local BallisticShotgunFire BSF;

    CurrentWeaponMode = NewMode;

    if (FireMode[0] != None)
    {
        BIF = BallisticInstantFire(FireMode[0]);
        if (BIF != None)
            BIF.SwitchWeaponMode(CurrentWeaponMode);
        else
        {
            BSF = BallisticShotgunFire(FireMode[0]);
            if (BSF != None)
                BSF.SwitchWeaponMode(CurrentWeaponMode);
        }
    }

    CheckBurstMode();
}

simulated function SetWeaponModeDirect(byte NewMode)
{
    if (NewMode >= WeaponModes.Length)
        return;

    CommonSwitchWeaponMode(NewMode);
}

//-----------------------------------------------------------------------------
// FIRE MODE MESSAGE
//-----------------------------------------------------------------------------

simulated function DisplayWeaponMode()
{
	local string ModeText;

	if (WeaponModes.Length == 0)
		return;

	if (CurrentWeaponMode >= WeaponModes.Length)
		return;

	ModeText = WeaponModes[CurrentWeaponMode].ModeName;

	if (ModeText == "")
		return;

	if (PlayerController(Instigator.Controller) != None)
		PlayerController(Instigator.Controller).ClientMessage("Fire Mode: "$ModeText);
}


//-----------------------------------------------------------------------------
// CHECK BURST MODE
//-----------------------------------------------------------------------------

simulated function CheckBurstMode()
{
	local BallisticInstantFire BF;

	if (FireMode[0] == None)
		return;

	BF = BallisticInstantFire(FireMode[0]);

	if (BF == None)
		return;

	if (CurrentWeaponMode >= WeaponModes.Length)
		return;

	BF.SwitchWeaponMode(CurrentWeaponMode);

}


//-----------------------------------------------------------------------------
// MELEE GUN LENGTH
//-----------------------------------------------------------------------------

final simulated function SetMeleeGunLength()
{
	// Reserved for ballistic gun-length handling.
}

final simulated function SetDefaultGunLength()
{
	// Reserved for ballistic gun-length handling.
}

//-----------------------------------------------------------------------------
// MELEE INPUT
//-----------------------------------------------------------------------------

exec simulated function MeleeHold()
{
	MeleeHoldImpl();
}

simulated function MeleeHoldImpl()
{
	if (MeleeFireMode == None)
		return;

	if (IsActionLocked())
		return;

	if (ClientState != WS_ReadyToFire)
		return;

	// Queue another melee prep while the current strike is still active.
	if (MeleeState == MS_Strike)
	{
		MeleeState = MS_StrikePending;
		ServerMeleeQueue();
		return;
	}

	if (MeleeState == MS_StrikePending)
		return;

	/*
		Do not interrupt an active reload.
		Queue the melee until the reload has finished.
	*/
	if (bIsReloading)
	{
		MeleeState = MS_Pending;
		return;
	}

	if (IsFiring())
	{
		MeleeState = MS_Pending;
		return;
	}

	if (bAimingRifle)
		return;

	MeleeState = MS_Held;
	MeleeHoldTime = 0.0;
	MeleeFireMode.HoldTime = 0.0;
	MeleeFireMode.HoldStartTime = Level.TimeSeconds;
	MeleeFireMode.bIsFiring = true;

	PlayThirdPersonMeleePrep();
	MeleeFireMode.PlayMeleeHold();
	SetMeleeGunLength();

	ServerMeleeHold();
}


//-----------------------------------------------------------------------------
// SERVER MELEE HOLD
//-----------------------------------------------------------------------------

function ServerMeleeHold()
{
    if (IsActionLocked())
        return;

    if (MeleeFireMode == None)
        return;

    MeleeState = MS_Held;

    MeleeHoldTime = 0.0;
    MeleeFireMode.HoldTime = 0.0;
    MeleeFireMode.HoldStartTime = Level.TimeSeconds;
    MeleeFireMode.Instigator = Instigator;
    MeleeFireMode.bIsFiring = true;

    MeleeTPAnimState = 1;
    MeleeTPAnimCount++;
    NetUpdateTime = Level.TimeSeconds - 1;

    if (!Instigator.IsLocallyControlled())
        PlayThirdPersonMeleePrep();

    MeleeFireMode.PlayPreFire();
    SetMeleeGunLength();
}

//-----------------------------------------------------------------------------
// MELEE RELEASE
//-----------------------------------------------------------------------------

exec simulated function MeleeRelease()
{
	MeleeReleaseImpl();
}


simulated function MeleeReleaseImpl()
{
	if (MeleeFireMode == None)
		return;

	if (ClientState != WS_ReadyToFire)
		return;

	switch (MeleeState)
	{
		case MS_Pending:
			MeleeState = MS_None;
			break;

		case MS_Held:
			MeleeFireMode.bIsFiring = false;

			MeleeState = MS_Strike;

			if (Instigator.IsLocallyControlled())
			{
				PlayThirdPersonMeleeFire();
				MeleeFireMode.PlayFiring();
			}

			ServerMeleeRelease();
			SetDefaultGunLength();
			break;

		case MS_StrikePending:
			MeleeState = MS_Strike;
			ServerMeleeQueueCancel();
			break;

	}
}


//=============================================================================
// SERVER MELEE RELEASE
//=============================================================================

final function ServerMeleeRelease()
{
    MeleeState = MS_Strike;

    if (MeleeFireMode == none)
        return;

    MeleeFireMode.Instigator = Instigator;
	
	MeleeFireMode.DoMeleeLunge();

    MeleeTPAnimState = 2;
    MeleeTPAnimCount++;
    NetUpdateTime = Level.TimeSeconds - 1;

    if (!Instigator.IsLocallyControlled())
    {
        PlayThirdPersonMeleeFire();
        MeleeFireMode.ServerPlayFiring();
    }

    MeleeFireMode.DoFireEffect();
    SetDefaultGunLength();
}

//=============================================================================
// SERVER MELEE QUEUE
//=============================================================================

final function ServerMeleeQueue()
{
    if (MeleeState == MS_Strike)
        MeleeState = MS_StrikePending;
}


//-----------------------------------------------------------------------------
// SERVER MELEE QUEUE CANCEL
//-----------------------------------------------------------------------------

final function ServerMeleeQueueCancel()
{
    if (MeleeState == MS_StrikePending)
        MeleeState = MS_Strike;
}

//-----------------------------------------------------------------------------
// MELEE STATE QUERY
//-----------------------------------------------------------------------------

simulated final function bool IsHoldingMelee()
{
	return MeleeState == MS_Held || MeleeState == MS_Strike || MeleeState == MS_StrikePending;
}

simulated function bool IsActionLocked()
{
    return bLaserToggleInProgress || bBallisticAltReload || bAltLoadPlaying;
}

simulated function CancelMeleeHold()
{
    if (MeleeState != MS_Held)
        return;

    MeleeState = MS_None;

    MeleeHoldTime = 0.0;
    MeleeFireMode.HoldTime = 0.0;
    MeleeFireMode.HoldStartTime = 0.0;
    MeleeFireMode.bIsFiring = false;

    SetDefaultGunLength();

    if (Role < ROLE_Authority)
        ServerCancelMeleeHold();
}

function ServerCancelMeleeHold()
{
    if (MeleeState != MS_Held)
        return;

    MeleeState = MS_None;

    MeleeHoldTime = 0.0;
    MeleeFireMode.HoldTime = 0.0;
    MeleeFireMode.HoldStartTime = 0.0;
    MeleeFireMode.bIsFiring = false;

    SetDefaultGunLength();
}


//=============================================================================
// SHARED LASER
//=============================================================================

simulated function bool HandleFlashlightToggle()
{
    if (!bHasLaser)
        return false;

    RequestLaserToggle();
    return true;
}

simulated function LightFire()
{
    if (bHasLaser)
        RequestLaserToggle();
    else
        Super.LightFire();
}

simulated function RequestLaserToggle()
{
    if (!bHasLaser)
        return;

    // Prevent laser activation during weapon bring-up
    if (ClientState == WS_BringUp)
        return;

    if (bIsReloading || IsActionLocked())
        return;

    if (bLaserToggleInProgress)
        return;

    if (KFHumanPawn(Instigator) != None)
    {
        if (KFHumanPawn(Instigator).TorchBatteryLife <= 0)
            return;
    }

    StartLaserToggleAnimation();
}

simulated function TryPendingLaserToggle()
{
    if (!bPendingLaserToggle || !bHasLaser)
        return;

    if (ClientState != WS_ReadyToFire)
        return;

    bPendingLaserToggle = false;
    RequestLaserToggle();
}

simulated function StartLaserToggleAnimation()
{
    if (ClientState == WS_Hidden || ClientState == WS_BringUp || bLaserToggleInProgress)
        return;

    if (LaserToggleAnim == '')
        return;

    bLaserToggleInProgress = true;
    LaserToggleActiveAnim = LaserToggleAnim;

    if (Role < ROLE_Authority)
        ServerBeginLaserToggle();

    PlayAnim(LaserToggleAnim, 1.0, 0.0);
}

function EnsureLaserBatteryProxy()
{
    if (!bHasLaser || LaserBatteryClass == None)
        return;

    if (FlashLight == None)
    {
        FlashLight = Effect_TacLightProjector(Spawn(LaserBatteryClass, Instigator));
    }
}

function ServerBeginLaserToggle()
{
    if (Role != ROLE_Authority)
        return;

    if (!bHasLaser)
        return;

    bLaserToggleInProgress = true;
}

function ServerEndLaserToggle()
{
    if (Role != ROLE_Authority)
        return;

    bLaserToggleInProgress = false;

    if (bReloadPending)
    {
        bReloadPending = false;
        ReloadMeNow();
    }
}
function ServerToggleLaser()
{
    if (Role != ROLE_Authority)
        return;

    if (!bHasLaser)
        return;

    // Do not use IsActionLocked() here.
    // The laser toggle animation deliberately holds that lock.
    if (bIsReloading || bBallisticAltReload || bAltLoadPlaying)
        return;

    if (!bLaserOn && KFHumanPawn(Instigator) != None)
    {
        if (KFHumanPawn(Instigator).TorchBatteryLife <= 0)
            return;
    }

    EnsureLaserBatteryProxy();

    if (FlashLight == None)
        return;

    bLaserOn = !bLaserOn;
    FlashLight.bHasLight = bLaserOn;

    if (Level.NetMode != NM_DedicatedServer)
        ClientSwitchLaser();

    if (bLaserOn)
        PlaySound(LaserOnSound,, 0.7,, 32);
    else
        PlaySound(LaserOffSound,, 0.7,, 32);
}

function ServerSetLaserOff()
{
    if (Role != ROLE_Authority)
        return;

    if (!bHasLaser || !bLaserOn)
        return;

    bLaserOn = false;

    if (FlashLight != None)
        FlashLight.bHasLight = false;

    if (Level.NetMode != NM_DedicatedServer)
        ClientSwitchLaser();

    if (!bSilentLaserOff)
        PlaySound(LaserOffSound,, 0.7,, 32);

    bSilentLaserOff = false;
}

simulated function ClientSwitchLaser()
{
    // Weapon-specific visual implementation.
}

simulated function CheckLaserBattery()
{
    if (Role != ROLE_Authority || !bLaserOn)
        return;

    if (Instigator == None)
        return;

    if (KFHumanPawn(Instigator) == None)
        return;

    if (KFHumanPawn(Instigator).TorchBatteryLife <= 0)
    {
        bLaserOn = false;

        if (FlashLight != None)
            FlashLight.bHasLight = false;

        if (Level.NetMode != NM_DedicatedServer)
            ClientSwitchLaser();

        PlaySound(LaserOffSound,, 0.7,, 32);
    }
}


//=============================================================================
// ANIMATION NOTIFIER
//=============================================================================

simulated function Notify_LaserToggle()
{
    if (Level.NetMode == NM_DedicatedServer)
        return;

    ServerToggleLaser();
}


//=============================================================================
// MELEE STRIKE COMPLETE
//=============================================================================

simulated function MeleeStrikeFinished()
{
	if (MeleeState == MS_StrikePending)
	{
		MeleeState = MS_Held;
		MeleeHoldTime = 0.0;
		MeleeFireMode.HoldTime = 0.0;
		MeleeFireMode.HoldStartTime = Level.TimeSeconds;
		MeleeFireMode.bIsFiring = true;

		PlayThirdPersonMeleePrep();
		MeleeFireMode.PlayMeleeHold();

		SetMeleeGunLength();

		ServerMeleeHold();
	}
	else
	{
		MeleeState = MS_None;

		MeleeHoldTime = 0.0;
		MeleeFireMode.HoldTime = 0.0;
		MeleeFireMode.HoldStartTime = 0.0;
		MeleeFireMode.bIsFiring = false;

		SetDefaultGunLength();
	}
}


//=============================================================================
// CHECK PENDING MELEE
//=============================================================================

simulated function CheckPendingMelee()
{
	if (MeleeState != MS_Pending)
		return;

	if (MeleeFireMode == None)
		return;

	if (ClientState != WS_ReadyToFire)
		return;

	if (bIsReloading)
		return;

	if (IsFiring())
		return;

	MeleeState = MS_Held;

	MeleeHoldTime = 0.0;
	MeleeFireMode.HoldTime = 0.0;
	MeleeFireMode.HoldStartTime = Level.TimeSeconds;

	PlayThirdPersonMeleePrep();
	MeleeFireMode.PlayMeleeHold();

	SetMeleeGunLength();

	ServerMeleeHold();
}


//=============================================================================
// RELOAD
//=============================================================================

exec function ReloadMeNow()
{
    local name SavedWeaponReloadAnim;

    if (ClientState == WS_BringUp)
        return;

    // Prevent another reload from starting during a shovel reload.
    if (bShovelReload || bBallisticReload)
        return;

    if (MeleeState == MS_Held || MeleeState == MS_Pending || MeleeState == MS_Strike || MeleeState == MS_StrikePending)
        return;

    // Queue reload while the laser toggle animation is playing.
    if (bLaserToggleInProgress)
    {
		bReloadPending = true;
        return;
    }

    if (IsActionLocked())
        return;

    if (bIsReloading || bBallisticReload || bBallisticAltReload || bBallisticReloadClipIn)
        return;

	UpdateMagCapacity(Instigator.PlayerReplicationInfo);

	//=========================================================================
	// FULL PRIMARY MAGAZINE
	//=========================================================================
	if (MagAmmoRemaining >= MagCapacity)
	{
		bReloadPending = false;

		if (!AllowAltReload())
			return;
	}

	//=========================================================================
	// PRIMARY AMMO CHECK
	//=========================================================================
	if (MagAmmoRemaining < MagCapacity && (AmmoAmount(0) - MagAmmoRemaining) <= 0)
	{
		bReloadPending = false;

		if (!AllowAltReload())
			return;
	}

	//=========================================================================
	// WAIT FOR FIRING COOLDOWN
	//=========================================================================
	if (FireMode[0].bIsFiring || FireMode[1].bIsFiring ||
		(FireMode[0].NextFireTime - Level.TimeSeconds) > 0.1)
	{
		bReloadPending = true;
		return;
	}
	
	//=============================================================================
	// DUAL WEAPON ADS RELOAD
	//=============================================================================

	if (bDualWeapon && bAimingRifle && !bDualReloadAfterSightHip)
	{
		bDualReloadAfterSightHip = true;

		ZoomOut(true);

		if (Role < ROLE_Authority)
			ServerZoomOut(false);

		return;
	}

	bReloadPending = false;

	//=========================================================================
	// PRIMARY RELOAD
	//=========================================================================
	if (MagAmmoRemaining < MagCapacity && AllowReload())
	{
		UpdateMagCapacity(Instigator.PlayerReplicationInfo);

		bReloadCancelRequested = false;
		bReloadResumePending = false;
		bBallisticClipOut = false;
		BallisticReloadStage = 0;
		ResetDualFireAnimationChannels();
		bBallisticReload = true;

		if (bShovelLoadPrimary)
		{
			// Suppress the superclass's initial third-person reload animation.
			SavedWeaponReloadAnim = WeaponReloadAnim;
			WeaponReloadAnim = '';
		}

		Super.ReloadMeNow();

		if (bShovelLoadPrimary)
		{
			WeaponReloadAnim = SavedWeaponReloadAnim;

			ShovelReloadMode = 0;
			BeginBallisticShovelReload();
		}

		return;
	}

	//=========================================================================
	// ALTERNATE RELOAD
	//=========================================================================
	
	if (AllowAltReload())
	{
		bReloadCancelRequested = false;
		bReloadResumePending = false;
		bBallisticClipOut = false;
		ResetDualFireAnimationChannels();
		bBallisticAltReload = true;
		BallisticReloadStage = 0;

		PlayAltReloadAnimation();

		return;
	}
}

simulated function bool AllowAltReload()
{
	return AltAmmoLoaded <= 0 && AmmoAmount(1) > 0;
}

simulated function UpdateMagCapacity(PlayerReplicationInfo PRI)
{
    local int PlusOneBonus;

    Super.UpdateMagCapacity(PRI);

    if (!bPlusOne)
        return;

    if (bDualWeapon)
        PlusOneBonus = 2;
    else
        PlusOneBonus = 1;

    if (MagAmmoRemaining >= PlusOneBonus)
        MagCapacity += PlusOneBonus;
    else if (MagAmmoRemaining > 0)
        MagCapacity += MagAmmoRemaining;
}

function GiveTo(Pawn Other, optional Pickup Pickup)
{
    Super.GiveTo(Other, Pickup);

    if (bPlusOne && KFWeaponPickup(Pickup) != None && Pickup.bDropped)
    {
        UpdateMagCapacity(Other.PlayerReplicationInfo);

        MagAmmoRemaining = Clamp(KFWeaponPickup(Pickup).MagAmmoRemaining, 0, MagCapacity);
    }
}

exec function ReloadAlt()
{
	if (ClientState == WS_BringUp)
        return;

    if (MeleeState == MS_Held || MeleeState == MS_Pending || MeleeState == MS_Strike || MeleeState == MS_StrikePending)
        return;

    if (IsActionLocked())
        return;

    if (bIsReloading || bBallisticReload || bBallisticReloadClipIn)
        return;

    if (Role < ROLE_Authority)
    {
		ServerReloadAlt();
        return;
    }

    StartAltReload();
}

function ServerReloadAlt()
{
	if (Role != ROLE_Authority)
        return;

    if (ClientState == WS_BringUp)
        return;

    if (MeleeState == MS_Held || MeleeState == MS_Pending || MeleeState == MS_Strike || MeleeState == MS_StrikePending)
        return;

    if (IsActionLocked())
        return;

    if (bIsReloading || bBallisticReload || bBallisticReloadClipIn)
        return;

    StartAltReload();
}

function StartAltReload()
{
    if (!AllowAltReload())
        return;

    bReloadCancelRequested = false;
    bReloadResumePending = false;
    bBallisticClipOut = false;
    ResetDualFireAnimationChannels();
    bBallisticAltReload = true;
    BallisticReloadStage = 0;

    PlayAltReloadAnimation();
}

simulated function PlayAltReloadAnimation()
{
    if (bAimingRifle)
        PerformZoom(false);

    if (WeaponReloadAltAnimation != '' && HasAnim(WeaponReloadAltAnimation))
    {
        if (Role == ROLE_Authority)
            ClientPlayAltReloadAnimation(WeaponReloadAltAnimation);

        PlayAnim(WeaponReloadAltAnimation, ReloadAnimRate, 0.0);
    }
    else
    {
        bBallisticAltReload = false;
        bBallisticReloadClipIn = false;
        BallisticReloadStage = 0;
        PlayIdle();
    }
}

simulated function ClientPlayAltReloadAnimation(name AnimName)
{
    if (bAimingRifle)
        PerformZoom(false);

    if (AnimName != '' && HasAnim(AnimName))
        PlayAnim(AnimName, ReloadAnimRate, 0.0);
}

simulated function WeaponTick(float dt)
{
    local float LastSeenSeconds, ReloadMulti;

    // Smoothly fade the sight offset in and out with the aiming transition.
    if (bAimingRifle)
        SightOffsetAlpha = FMin(SightOffsetAlpha + (dt / FMax(ZoomTime, 0.01)), 1.0);
    else
        SightOffsetAlpha = FMax(SightOffsetAlpha - (dt / FMax(ZoomTime, 0.01)), 0.0);

    CheckLaserBattery();

    //=========================================================================
    // PENDING RELOAD
    //=========================================================================
    // Process pending reloads on both client and server.
    // Wait until the laser toggle animation and other reload locks have cleared.

    if (Instigator != None && bReloadPending &&
        ClientState != WS_BringUp &&
        !bLaserToggleInProgress &&
        !bIsReloading &&
        !bBallisticReload &&
        !bBallisticAltReload &&
        !bBallisticReloadClipIn &&
        !FireMode[0].bIsFiring &&
        !FireMode[1].bIsFiring &&
        (FireMode[0].NextFireTime - Level.TimeSeconds) <= 0.1)
    {
        bReloadPending = false;

        UpdateMagCapacity(Instigator.PlayerReplicationInfo);

        if (MagAmmoRemaining < MagCapacity || AllowAltReload())
            ReloadMeNow();

        return;
    }

    if (bHasAimingMode)
    {
        if (bForceLeaveIronsights)
        {
            if (bAimingRifle)
            {
                ZoomOut(true);

                if (Role < ROLE_Authority)
                    ServerZoomOut(false);
            }

            bForceLeaveIronsights = false;
        }

        if (ForceZoomOutTime > 0)
        {
            if (bAimingRifle)
            {
                if (Level.TimeSeconds - ForceZoomOutTime > 0)
                {
                    ForceZoomOutTime = 0;

                    ZoomOut(true);

                    if (Role < ROLE_Authority)
                        ServerZoomOut(false);
                }
            }
            else
            {
                ForceZoomOutTime = 0;
            }
        }
    }

    if ((Level.NetMode == NM_Client) || Instigator == None || KFFriendlyAI(Instigator.Controller) == none && Instigator.PlayerReplicationInfo == None)
        return;

    if (!bHasLaser && FlashLight != none)
    {
        AdjustLightGraphic();

        if (FlashLight.bHasLight)
        {
            if (Instigator.Health <= 0 || KFHumanPawn(Instigator).TorchBatteryLife <= 0 || Instigator.PendingWeapon != none)
            {
                KFHumanPawn(Instigator).bTorchOn = false;
                ServerSpawnLight();
            }
        }
    }

    UpdateMagCapacity(Instigator.PlayerReplicationInfo);

    if (!bIsReloading)
    {
        if (!Instigator.IsHumanControlled())
        {
            LastSeenSeconds = Level.TimeSeconds - Instigator.Controller.LastSeenTime;

            if (MagAmmoRemaining == 0 || ((LastSeenSeconds >= 5 || LastSeenSeconds > MagAmmoRemaining) && MagAmmoRemaining < MagCapacity))
                ReloadMeNow();
        }
    }
    else
    {
        if (bBallisticReload)
            return;

        if (bBallisticReloadClipIn)
            return;

        if ((Level.TimeSeconds - ReloadTimer) >= ReloadRate)
        {
            if (AmmoAmount(0) <= MagCapacity && !bHoldToReload)
            {
                MagAmmoRemaining = AmmoAmount(0);
                ActuallyFinishReloading();
            }
            else
            {
                if (KFPlayerReplicationInfo(Instigator.PlayerReplicationInfo) != none && KFPlayerReplicationInfo(Instigator.PlayerReplicationInfo).ClientVeteranSkill != none)
                {
                    ReloadMulti = KFPlayerReplicationInfo(Instigator.PlayerReplicationInfo).ClientVeteranSkill.Static.GetReloadSpeedModifier(KFPlayerReplicationInfo(Instigator.PlayerReplicationInfo), self);
                }
                else
                {
                    ReloadMulti = 1.0;
                }

                if (MagAmmoRemaining < MagCapacity)
                {
                    AddReloadedAmmo();

                    if (bHoldToReload)
                        NumLoadedThisReload++;
                }

                if (MagAmmoRemaining >= MagCapacity || MagAmmoRemaining >= AmmoAmount(0) || !bHoldToReload || bDoSingleReload)
                    ActuallyFinishReloading();
                else if (Level.NetMode != NM_Client)
                    Instigator.SetAnimAction(WeaponReloadAnim);
            }
        }
        else if (bIsReloading && !bReloadEffectDone && Level.TimeSeconds - ReloadTimer >= ReloadRate / 2)
        {
            bReloadEffectDone = true;
            ClientReloadEffects();
        }
    }
}


//=============================================================================
// VENTING
//=============================================================================

simulated function bool CanVent()
{
    return false;
}

simulated function StartVenting()
{
    if (!CanVent())
        return;

    if (Role < ROLE_Authority)
        ServerStartVenting();

    bIsVenting = true;
}

simulated function StopVenting()
{
    if (Role < ROLE_Authority)
        ServerStopVenting();

    bIsVenting = false;
}

simulated function HandleVentInput(bool bPressed)
{
    if (bPressed)
        StartVenting();
    else
        StopVenting();
}

function ServerStartVenting()
{
    if (!CanVent())
        return;

    bIsVenting = true;
}

function ServerStopVenting()
{
    bIsVenting = false;
}

simulated function ClearVenting()
{
    if (Role < ROLE_Authority)
        ServerStopVenting();

    bIsVenting = false;
}


//=============================================================================
// SHOVEL RELOAD
//=============================================================================

function BeginBallisticShovelReload()
{
    CurrentShovelLoadAmount = GetShovelLoadAmount();

	ShovelReloadFireBlockTime = Level.TimeSeconds + 0.5;
    bShovelReload = true;
    bShovelReloadCancelRequested = false;
    bShovelReloadEndRequested = false;
    bShovelReloadStopRequested = false;
    bShovelReloadLooping = false;

    bShovelReloadEmptyStart = (ShovelReloadMode == 0 && MagAmmoRemaining <= 0);

    ShovelReloadNormalCapacity = MagCapacity;

    if (ShovelReloadMode == 0)
        bShovelReloadEmpty = MagAmmoRemaining <= 0;
    else
        bShovelReloadEmpty = AltAmmoLoaded <= 0;

    if (Role < ROLE_Authority)
        ServerBeginShovelReload(bShovelReloadEmptyStart, ShovelReloadNormalCapacity, ShovelReloadMode);

    PlayShovelReloadStartAnimation();
}

// Default Ballistic shovel behaviour.
// Individual weapons can override this.

function int GetShovelLoadAmount()
{
    return 1;
}

simulated function name GetShovelReloadStartAnimation()
{
    if (bShovelReloadEmpty && bShovelLoadEmptyStart &&
        ShovelReloadEmptyStartAnimation != '' &&
        HasAnim(ShovelReloadEmptyStartAnimation))
        return ShovelReloadEmptyStartAnimation;

    return ShovelReloadStartAnimation;
}

simulated function name GetShovelReloadLoopAnimation()
{
    if (bShovelReloadEmpty && bShovelLoadEmptyLoop &&
        ShovelReloadEmptyLoopAnimation != '' &&
        HasAnim(ShovelReloadEmptyLoopAnimation))
        return ShovelReloadEmptyLoopAnimation;

    return ShovelReloadLoopAnimation;
}

simulated function name GetShovelReloadEndAnimation()
{
    if (bShovelReloadEmpty && bShovelLoadEmptyEnd &&
        ShovelReloadEmptyEndAnimation != '' &&
        HasAnim(ShovelReloadEmptyEndAnimation))
        return ShovelReloadEmptyEndAnimation;

    return ShovelReloadEndAnimation;
}

simulated function PlayShovelReloadStartAnimation()
{
    local name AnimName;

    AnimName = GetShovelReloadStartAnimation();

    if (AnimName != '' && HasAnim(AnimName))
    {
        if (Role == ROLE_Authority)
            ClientPlayShovelReloadAnimation(AnimName, bShovelReloadEmptyStart, ShovelReloadNormalCapacity, ShovelReloadMode);

        PlayAnim(AnimName, ReloadAnimRate, 0.0);
        return;
    }

    PlayIdle();
}

simulated function ClientPlayShovelReloadAnimation(name AnimName, bool bEmptyStart, int NormalCapacity, byte ReloadMode)
{
    bShovelReload = true;
    bShovelReloadEmptyStart = bEmptyStart;
    ShovelReloadNormalCapacity = NormalCapacity;
    ShovelReloadMode = ReloadMode;

    if (AnimName != '' && HasAnim(AnimName))
        PlayAnim(AnimName, ReloadAnimRate, 0.0);
}

simulated function PlayShovelReloadLoopAnimation()
{
    local name AnimName;

    AnimName = GetShovelReloadLoopAnimation();

    if (AnimName != '' && HasAnim(AnimName))
    {
        bShovelReloadLooping = true;

        if (Role == ROLE_Authority)
        {
            // Play one third-person reload animation per shovel-load loop.
            if (Instigator != None)
                Instigator.SetAnimAction(WeaponReloadAnim);

            ClientPlayShovelReloadAnimation(
                AnimName,
                bShovelReloadEmptyStart,
                ShovelReloadNormalCapacity,
                ShovelReloadMode
            );
        }

        PlayAnim(AnimName, ReloadAnimRate, 0.0);
        return;
    }

    PlayIdle();
}

simulated function PlayShovelReloadEndAnimation()
{
    local name AnimName;

    AnimName = GetShovelReloadEndAnimation();

    if (AnimName != '' && HasAnim(AnimName))
    {
        if (Role == ROLE_Authority)
            ClientPlayShovelReloadAnimation(AnimName, bShovelReloadEmptyStart, ShovelReloadNormalCapacity, ShovelReloadMode);

        PlayAnim(AnimName, ReloadAnimRate, 0.0);
        return;
    }

    PlayIdle();
}

function ServerCancelShovelReload()
{
    if (!bShovelReload)
        return;

    bShovelReloadStopRequested = true;
}


//=============================================================================
// RELOAD CANCELLATION
//=============================================================================

simulated function bool InterruptReload()
{
	if (bSuppressStartFireReloadInterrupt)
		return false;

	if (bBallisticAltReload && !bPuttingDown)
		return false;

	if (bShovelReload)
	{
		bShovelReloadCancelRequested = true;

		if (Role < ROLE_Authority)
			ServerCancelShovelReload();

		return true;
	}

	if (bBallisticReload || bBallisticReloadClipIn)
		return false;
		
	if (!bIsReloading && !bBallisticAltReload && BallisticReloadStage == 0)
		return false;

	bReloadCancelRequested = true;
	bBallisticReloadClipIn = false;

	if (bBallisticAltReload)
	{
		bReloadCancelRequested = true;
		bBallisticReloadClipIn = false;
		bIsReloading = false;

		if (BallisticReloadStage == 0)
		{
			bReloadResumePending = true;
			bAltReloadResumePending = true;
			bReloadCancelRequested = false;

			if (!bPuttingDown)
				PlayAltReloadResumeAnimation();

			return true;
		}

		bReloadResumePending = true;
		bReloadCancelRequested = false;

		if (!bPuttingDown)
			PlayAltReloadResumeAnimation();

		return true;
	}

	bIsReloading = false;
	bBallisticReload = false;

	switch (BallisticReloadStage)
	{
		case 0:
			bReloadResumePending = false;
			bReloadCancelRequested = false;

			if (!bPuttingDown)
				PlayReloadFinishAnimation();
			break;

		case 1:
			bReloadResumePending = true;
			bReloadCancelRequested = false;

			if (!bPuttingDown)
				PlayReloadResumeAnimation();
			break;

		case 2:
			bReloadResumePending = true;
			bReloadCancelRequested = false;

			if (!bPuttingDown)
				PlayReloadResumeAnimation2();
			break;

		case 3:
			bReloadResumePending = false;
			bReloadCancelRequested = false;
			BallisticReloadStage = 0;

			if (!bPuttingDown && !bDualWeapon)
			{
				PlayAnim(SelectAnim, SelectAnimRate, 0.0);
			}
			break;
	}

	return true;
}


//=============================================================================
// RELOAD RESUME
//=============================================================================

simulated function PlayReloadResumeAnimation()
{

    if (WeaponReloadResumeAnimation != '' && HasAnim(WeaponReloadResumeAnimation))
    {
        bReloadResumePlaying = true;
        PlayAnim(WeaponReloadResumeAnimation, 1.0, 0.0);
    }
    else
        PlayIdle();
}

simulated function PlayReloadResumeAnimation2()
{
    if (WeaponReloadResumeAnimation2 != '' && HasAnim(WeaponReloadResumeAnimation2))
    {
        bReloadResumePlaying = true;
        PlayAnim(WeaponReloadResumeAnimation2, 1.0, 0.0);
    }
    else
        PlayIdle();
}

simulated function PlayAltReloadResumeAnimation()
{
	if (WeaponReloadAltResumeAnimation != '' && HasAnim(WeaponReloadAltResumeAnimation))
	{
		bReloadResumePlaying = true;
		PlayAnim(WeaponReloadAltResumeAnimation, 1.0, 0.0);
	}
	else
		PlayIdle();
}

function ServerClipIn()
{
    UpdateMagCapacity(Instigator.PlayerReplicationInfo);

    if (AmmoAmount(0) >= MagCapacity)
        MagAmmoRemaining = MagCapacity;
    else
        MagAmmoRemaining = AmmoAmount(0);

    bBallisticReload = false;
    bReloadEffectDone = false;
    bReloadResumePending = false;
    bIsReloading = true;
    bBallisticReloadClipIn = true;

    BallisticReloadStage = 0;
}

function ServerReloadAnimationFinished()
{
    if (Role != ROLE_Authority)
        return;

    bIsReloading = false;
    bBallisticReload = false;
    bBallisticReloadClipIn = false;
    bReloadEffectDone = false;
    bReloadResumePending = false;
    BallisticReloadStage = 0;
}


//=============================================================================
// RELOAD FINISH
//=============================================================================

simulated function PlayReloadFinishAnimation()
{
	if (WeaponReloadFinishAnimation != '')
		PlayAnim(WeaponReloadFinishAnimation, 1.0, 0.0);
	else
		PlayIdle();
}

simulated function ActuallyFinishReloading()
{
    Super.ActuallyFinishReloading();

    if (FireMode[0] != None && BallisticInstantFire(FireMode[0]) != None)
    {
        BallisticInstantFire(FireMode[0]).ResetBurst();
        BallisticInstantFire(FireMode[0]).ResetDualFire();
    }
}

simulated function bool WasLastDualFireLeft()
{
    if (FireMode[0] == None)
        return false;

    if (BallisticInstantFire(FireMode[0]) == None)
        return false;

    return BallisticInstantFire(FireMode[0]).bLastDualFireLeft;
}

//=============================================================================
// CLIP NOTIFIERS
//=============================================================================

simulated function Notify_ClipHit()
{
    class'BUtil'.static.PlayFullSound(self, ClipHitSound, true);
}

simulated function Notify_SlideIn()
{
    class'BUtil'.static.PlayFullSound(self, SlideInSound, true);
}

simulated function Notify_SlideOut()
{
    class'BUtil'.static.PlayFullSound(self, SlideOutSound, true);
}

simulated function Notify_ClipOut()
{
	bBallisticClipOut = true;

	if (!bDualWeapon)
		BallisticReloadStage = 1;

	class'BUtil'.static.PlayFullSound(self, ClipOutSound, true);
}

simulated function Notify_ClipIn()
{
    bBallisticClipOut = false;
    bReloadResumePending = false;
    bBallisticReloadClipIn = true;
    bBallisticReload = false;

    UpdateMagCapacity(Instigator.PlayerReplicationInfo);

    class'BUtil'.static.PlayFullSound(self, ClipInSound, true);

    if (Role == ROLE_Authority)
        AddReloadedAmmo();
    else
        ServerClipIn();

    BallisticReloadStage = 0;
}

simulated function Notify_ClipOutAlt()
{
	bBallisticClipOut = true;

	if (!bDualWeapon)
		BallisticReloadStage = 1;

	class'BUtil'.static.PlayFullSound(self, ClipOutAltSound, true);
}

simulated function Notify_ClipInAlt()
{
	bBallisticClipOut = false;
	bReloadResumePending = false;
	bAltReloadResumePending = false;
	bBallisticReload = false;

	if (Role == ROLE_Authority && AltAmmoLoaded <= 0 && AmmoAmount(1) > 0)
	{
		ConsumeAmmo(1, 1);
		AltAmmoLoaded = 1;
	}

	class'BUtil'.static.PlayFullSound(self, ClipInAltSound, true);

	BallisticReloadStage = 0;
}

simulated function Notify_CockStart()
{
    class'BUtil'.static.PlayFullSound(self, CockSound, true);
}

simulated function Notify_HandleWeapon()
{
    class'BUtil'.static.PlayFullSound(self, HandSound, true);
}

simulated function Notify_ClipOut1()
{
    class'BUtil'.static.PlayFullSound(self, ClipOutSound, true);
}

simulated function Notify_ClipOut2()
{
    BallisticReloadStage = 1;
    class'BUtil'.static.PlayFullSound(self, ClipOutSound, true);
}

simulated function Notify_ClipOut3()
{
	BallisticReloadStage = 1;

	class'BUtil'.static.PlayFullSound(self, ClipOutSound, true);
}

simulated function Notify_ClipIn3()
{
    BallisticReloadStage = 0;
    bBallisticReload = false;
    bReloadResumePending = false;

    UpdateMagCapacity(Instigator.PlayerReplicationInfo);

    if (AmmoAmount(0) >= MagCapacity)
        MagAmmoRemaining = MagCapacity;
    else
        MagAmmoRemaining = AmmoAmount(0);

    class'BUtil'.static.PlayFullSound(self, ClipInSound, true);

    if (Role < ROLE_Authority)
        ServerClipIn();

    if (FireMode[0] != None)
        BallisticInstantFire(FireMode[0]).ResetDualFire();
}

simulated function Notify_ClipIn1()
{
	BallisticReloadStage = 2;
	class'BUtil'.static.PlayFullSound(self, ClipInSound, true);

	if (BallisticInstantFire(FireMode[0]) != None)
		BallisticInstantFire(FireMode[0]).bDualFireLeft = false;
}

simulated function Notify_ClipIn2()
{
    BallisticReloadStage = 3;
    bBallisticReload = false;
    bBallisticReloadClipIn = true;

    UpdateMagCapacity(Instigator.PlayerReplicationInfo);

    if (AmmoAmount(0) >= MagCapacity)
        MagAmmoRemaining = MagCapacity;
    else
        MagAmmoRemaining = AmmoAmount(0);

    class'BUtil'.static.PlayFullSound(self, ClipInSound, true);

    if (Role < ROLE_Authority)
        ServerClipIn();

    if (BallisticInstantFire(FireMode[0]) != None)
        BallisticInstantFire(FireMode[0]).bDualFireLeft = false;
}

simulated function Notify_ShellAlt()
{
    class'BUtil'.static.PlayFullSound(self, ShellAltInSound, true);

    if (Role == ROLE_Authority && AltAmmoLoaded <= 0 && AmmoAmount(1) > 0)
    {
        ConsumeAmmo(1, 1);
        AltAmmoLoaded = 1;
    }

    SetAltLoaded();
}

simulated function Notify_SwipePoint1()
{
    if (Role != ROLE_Authority)
        return;

    if (MeleeState != MS_None && MeleeFireMode != none)
    {
        MeleeFireMode.ProcessSwipePoint(0);
    }
    else if (FireMode[0] != none && BallisticMeleeFire(FireMode[0]) != none)
    {
        BallisticMeleeFire(FireMode[0]).ProcessSwipePoint(0);
    }
    else if (FireMode[1] != none && BallisticMeleeFire(FireMode[1]) != none)
    {
        BallisticMeleeFire(FireMode[1]).ProcessSwipePoint(0);
    }
}

simulated function Notify_SwipePoint2()
{
    if (Role != ROLE_Authority)
        return;

    if (MeleeState != MS_None && MeleeFireMode != none)
    {
        MeleeFireMode.ProcessSwipePoint(1);
    }
    else if (FireMode[0] != none && BallisticMeleeFire(FireMode[0]) != none)
    {
        BallisticMeleeFire(FireMode[0]).ProcessSwipePoint(1);
    }
    else if (FireMode[1] != none && BallisticMeleeFire(FireMode[1]) != none)
    {
        BallisticMeleeFire(FireMode[1]).ProcessSwipePoint(1);
    }
}

simulated function Notify_SwipePoint3()
{
    if (Role != ROLE_Authority)
        return;

    if (MeleeState != MS_None && MeleeFireMode != none)
    {
        MeleeFireMode.ProcessSwipePoint(2);
    }
    else if (FireMode[0] != none && BallisticMeleeFire(FireMode[0]) != none)
    {
        BallisticMeleeFire(FireMode[0]).ProcessSwipePoint(2);
    }
    else if (FireMode[1] != none && BallisticMeleeFire(FireMode[1]) != none)
    {
        BallisticMeleeFire(FireMode[1]).ProcessSwipePoint(2);
    }
}

simulated function Notify_SwipePoint4()
{
    if (Role != ROLE_Authority)
        return;

    if (MeleeState != MS_None && MeleeFireMode != none)
    {
        MeleeFireMode.ProcessSwipePoint(3);
    }
    else if (FireMode[0] != none && BallisticMeleeFire(FireMode[0]) != none)
    {
        BallisticMeleeFire(FireMode[0]).ProcessSwipePoint(3);
    }
    else if (FireMode[1] != none && BallisticMeleeFire(FireMode[1]) != none)
    {
        BallisticMeleeFire(FireMode[1]).ProcessSwipePoint(3);
    }
}

simulated function Notify_SwipePoint5()
{
    if (Role != ROLE_Authority)
        return;

    if (MeleeState != MS_None && MeleeFireMode != none)
    {
        MeleeFireMode.ProcessSwipePoint(4);
    }
    else if (FireMode[0] != none && BallisticMeleeFire(FireMode[0]) != none)
    {
        BallisticMeleeFire(FireMode[0]).ProcessSwipePoint(4);
    }
    else if (FireMode[1] != none && BallisticMeleeFire(FireMode[1]) != none)
    {
        BallisticMeleeFire(FireMode[1]).ProcessSwipePoint(4);
    }
}


//=============================================================================
// ALT RELOAD NOTIFIERS
//=============================================================================

simulated function Notify_ClipOutAlt1()
{
    BallisticReloadStage = 1;

    class'BUtil'.static.PlayFullSound(self, ClipOutAltSound, true);
}

simulated function Notify_ClipOutAlt2()
{
    BallisticReloadStage = 2;

    class'BUtil'.static.PlayFullSound(self, ClipOutAltSound, true);
}

simulated function Notify_ClipOutAlt3()
{
    BallisticReloadStage = 3;

    class'BUtil'.static.PlayFullSound(self, ClipOutAltSound, true);
}

simulated function Notify_ClipInAlt1()
{
    if (Role == ROLE_Authority && AltAmmoLoaded < 2 && AmmoAmount(1) > 0)
    {
        ConsumeAmmo(1, 1);
        AltAmmoLoaded++;
    }

    BallisticReloadStage = 2;

    class'BUtil'.static.PlayFullSound(self, ClipInAltSound, true);
}

simulated function Notify_ClipInAlt2()
{
    if (Role == ROLE_Authority && AltAmmoLoaded < 2 && AmmoAmount(1) > 0)
    {
        ConsumeAmmo(1, 1);
        AltAmmoLoaded++;
    }

    BallisticReloadStage = 3;

    class'BUtil'.static.PlayFullSound(self, ClipInAltSound, true);
}

simulated function Notify_ClipInAlt3()
{
    if (Role == ROLE_Authority && AltAmmoLoaded < 2 && AmmoAmount(1) > 0)
    {
        ConsumeAmmo(1, 1);
        AltAmmoLoaded++;
    }

    BallisticReloadStage = 0;

    class'BUtil'.static.PlayFullSound(self, ClipInAltSound, true);
}


//=============================================================================
// SHOVEL NOTIFIERS
//=============================================================================

simulated function Notify_ShovelStart()
{
    class'BUtil'.static.PlayFullSound(self, ShovelStartSound, true);
}

simulated function Notify_ShovelLoop()
{
    class'BUtil'.static.PlayFullSound(self, ShovelLoopSound, true);
}

simulated function Notify_ShovelEnd()
{
    class'BUtil'.static.PlayFullSound(self, ShovelEndSound, true);
}

simulated function Notify_ShellInSmall()
{
    class'BUtil'.static.PlayFullSound(self, ClipInSound, true);
    HandleShovelShellIn(1);
}

simulated function Notify_ShellInLarge()
{
    class'BUtil'.static.PlayFullSound(self, ClipInLargeSound, true);
    HandleShovelShellIn(CurrentShovelLoadAmount);
}

simulated function Notify_ShellLoopCheck()
{
    HandleShovelLoopCheck();
}


//=============================================================================
// SHOVEL HANDLERS
//=============================================================================

function ServerBeginShovelReload(bool bEmptyStart, int NormalCapacity, byte ReloadMode)
{
	ShovelReloadFireBlockTime = Level.TimeSeconds + 0.5;

    bShovelReload = true;
    bShovelReloadEmptyStart = bEmptyStart;
    ShovelReloadNormalCapacity = NormalCapacity;
    ShovelReloadMode = ReloadMode;

    bShovelReloadCancelRequested = false;
    bShovelReloadEndRequested = false;
    bShovelReloadStopRequested = false;
    bShovelReloadLooping = false;
}

simulated function ClientBeginShovelReload(bool bEmptyStart, int NormalCapacity, byte ReloadMode)
{
    ShovelReloadFireBlockTime = Level.TimeSeconds + 0.5;

    bShovelReload = true;
    bShovelReloadEmptyStart = bEmptyStart;
    ShovelReloadNormalCapacity = NormalCapacity;
    ShovelReloadMode = ReloadMode;

    bShovelReloadCancelRequested = false;
    bShovelReloadEndRequested = false;
    bShovelReloadStopRequested = false;
    bShovelReloadLooping = false;
}

simulated function HandleShovelShellIn(int LoadAmount)
{
    if (Role < ROLE_Authority)
        return;

    if (!bShovelReload || LoadAmount <= 0)
        return;

    if (ShovelReloadMode == 0)
        AddShovelPrimaryAmmo(LoadAmount);
    else
        AddShovelSecondaryAmmo(LoadAmount);
}

function ServerShovelShellIn(int LoadAmount)
{
	if (!bShovelReload)
        return;

    if (LoadAmount <= 0)
        return;

    if (ShovelReloadMode == 0)
        AddShovelPrimaryAmmo(LoadAmount);
    else
        AddShovelSecondaryAmmo(LoadAmount);
}

simulated function AddShovelPrimaryAmmo(int LoadAmount)
{
    local int ActualLoadAmount;
    local int TargetCapacity;

    if (Role != ROLE_Authority)
        return;

    if (!bShovelReload)
        return;

    if (LoadAmount <= 0)
        return;

    if (bShovelReloadEmptyStart && bPlusOne)
        TargetCapacity = ShovelReloadNormalCapacity;
    else
        TargetCapacity = MagCapacity;

    ActualLoadAmount = LoadAmount;

    if (ActualLoadAmount > TargetCapacity - MagAmmoRemaining)
        ActualLoadAmount = TargetCapacity - MagAmmoRemaining;

    if (ActualLoadAmount <= 0)
        return;

    MagAmmoRemaining += ActualLoadAmount;
}

simulated function AddShovelSecondaryAmmo(int LoadAmount)
{
    local int AvailableAmmo;
    local int ActualLoadAmount;

    if (Role != ROLE_Authority)
        return;

    AvailableAmmo = AmmoAmount(1);

    if (AvailableAmmo <= 0)
        return;

    ActualLoadAmount = LoadAmount;

    if (ActualLoadAmount > AvailableAmmo)
        ActualLoadAmount = AvailableAmmo;

    if (ActualLoadAmount <= 0)
        return;

    if (ConsumeAmmo(1, ActualLoadAmount))
        AltAmmoLoaded += ActualLoadAmount;
}

simulated function HandleShovelLoopCheck()
{	
	if (!bShovelReload)
        return;

    if (bShovelReloadCancelRequested || bShovelReloadStopRequested)
    {
        bShovelReloadCancelRequested = false;
        bShovelReloadStopRequested = false;
        bShovelReloadEndRequested = true;
        return;
    }

    if (ShovelReloadMode == 0)
    {
        UpdateMagCapacity(Instigator.PlayerReplicationInfo);

        if (MagAmmoRemaining >= MagCapacity ||
            AmmoAmount(0) <= MagAmmoRemaining)
        {
            bShovelReloadEndRequested = true;
            return;
        }
    }
    else
    {
        if (AmmoAmount(1) <= 0)
        {
            bShovelReloadEndRequested = true;
            return;
        }
    }

    bShovelReloadEndRequested = false;
}

//=============================================================================
// Third Person
//=============================================================================

simulated function AttachToPawn(Pawn P)
{
    local name BoneName;
    local BallisticAttachment AltAttachment;

    Super.AttachToPawn(P);

    if (!bDualWeapon)
    {
        bCamoMaterialsReady = true;
        CacheCamoMaterials();
        ApplyCamoMaterials();
        return;
    }

    if (AltThirdPersonActor == None)
    {
        AltThirdPersonActor = Spawn(AttachmentClass, Owner);

        if (InventoryAttachment(AltThirdPersonActor) != None)
            InventoryAttachment(AltThirdPersonActor).InitFor(self);

        AltAttachment = BallisticAttachment(AltThirdPersonActor);

        if (AltAttachment != None)
            AltAttachment.SetDualMesh(true);
    }
    else
        AltThirdPersonActor.NetUpdateTime = Level.TimeSeconds - 1;

    if (AltThirdPersonActor == None)
    {
        bCamoMaterialsReady = true;
        CacheCamoMaterials();
        ApplyCamoMaterials();
        return;
    }

    BoneName = P.GetOffhandBoneFor(self);

    if (BoneName == '')
    {
        AltThirdPersonActor.SetLocation(P.Location);
        AltThirdPersonActor.SetBase(P);
    }
    else
        P.AttachToBone(AltThirdPersonActor, BoneName);

    bCamoMaterialsReady = true;

    CacheCamoMaterials();
    ApplyCamoMaterials();
}

simulated function PlayAltThirdPersonFlash()
{
    local BallisticAttachment AltAttachment;

    if (AltThirdPersonActor == None)
        return;

    AltAttachment = BallisticAttachment(AltThirdPersonActor);

    if (AltAttachment == None)
        return;

    AltAttachment.DoFlashEmitter();
}

simulated function PlayThirdPersonMeleePrep()
{
    local BallisticAttachment WeapAttach;

    if (ThirdPersonActor == None)
        return;

    WeapAttach = BallisticAttachment(ThirdPersonActor);

    if (WeapAttach == None)
        return;

    WeapAttach.PlayThirdPersonMeleePrep();
}

simulated function PlayThirdPersonMeleeFire()
{
    local BallisticAttachment WeapAttach;

    if (ThirdPersonActor == None)
        return;

    WeapAttach = BallisticAttachment(ThirdPersonActor);

    if (WeapAttach == None)
        return;

    WeapAttach.PlayThirdPersonMeleeFire();
}

//=============================================================================
// THIRD-PERSON GRENADE ANIMATION REPLICATION
//=============================================================================

function SetGrenadeTPAnim(byte AnimState, byte Mode)
{
    local BallisticAttachment WeapAttach;

    if (Role != ROLE_Authority)
        return;

    GrenadeTPFireMode = Mode;
    MeleeTPAnimState = AnimState;
    MeleeTPAnimCount++;

    if (ThirdPersonActor == None)
        return;

    WeapAttach = BallisticAttachment(ThirdPersonActor);

    if (WeapAttach == None)
        return;

    if (AnimState == 3)
        WeapAttach.PlayThirdPersonGrenadePrep(Mode);
    else if (AnimState == 4)
        WeapAttach.PlayThirdPersonGrenadeThrow(Mode);
    else if (AnimState == 5)
        WeapAttach.CancelThirdPersonGrenade();
}

simulated function PlayThirdPersonGrenadePrep(byte Mode)
{
    local BallisticAttachment WeapAttach;

    if (ThirdPersonActor == None)
        return;

    WeapAttach = BallisticAttachment(ThirdPersonActor);

    if (WeapAttach == None)
        return;

    WeapAttach.PlayThirdPersonGrenadePrep(Mode);
}

simulated function PlayThirdPersonGrenadeThrow(byte Mode)
{
    local BallisticAttachment WeapAttach;

    if (ThirdPersonActor == None)
        return;

    WeapAttach = BallisticAttachment(ThirdPersonActor);

    if (WeapAttach == None)
        return;

    WeapAttach.PlayThirdPersonGrenadeThrow(Mode);
}

simulated function CancelThirdPersonGrenade()
{
    local BallisticAttachment WeapAttach;

    if (ThirdPersonActor == None)
        return;

    WeapAttach = BallisticAttachment(ThirdPersonActor);

    if (WeapAttach == None)
        return;

    WeapAttach.CancelThirdPersonGrenade();
}


//=============================================================================
// Iron Sight Code
//=============================================================================

simulated exec function IronSightZoomIn()
{
	if( bHasAimingMode )
	{
        if (ClientState == WS_BringUp)
            return;

        if( Owner != none && Owner.Physics == PHYS_Falling &&
            Owner.PhysicsVolume.Gravity.Z <= class'PhysicsVolume'.default.Gravity.Z )
        {
            return;
        }

		if( bIsReloading || bReloadResumePlaying || bBallisticAltReload || IsHoldingMelee() || !CanZoomNow() )
			return;

		PerformZoom(True);
	}
}

simulated exec function ToggleIronSights()
{
    if( bHasAimingMode )
    {
        if (ClientState == WS_BringUp)
            return;

        if (bReloadResumePlaying)
            return;

        if( bAimingRifle )
		{
			if (bBallisticAltReload)
				return;

			PerformZoom(false);
		}
        else
        {
            if( Owner != none && Owner.Physics == PHYS_Falling &&
                Owner.PhysicsVolume.Gravity.Z <= class'PhysicsVolume'.default.Gravity.Z )
            {
                return;
            }

            if (IsHoldingMelee())
                return;

            if( bIsReloading || bBallisticAltReload || !CanZoomNow() )
				return;

            PerformZoom(True);
        }
    }
}

//=============================================================================
// PUT DOWN & PULL OUT
//=============================================================================

simulated function BringUp(optional Weapon PrevWeapon)
{
	local int Mode;
	local bool bResumeReload;
	local bool bPlayingBringUpAnim;
	local KFPlayerController Player;

	HandleSleeveSwapping();
	
	if (bHasLaser)
		EnsureLaserBatteryProxy();

	Player = KFPlayerController(Instigator.Controller);

	if (KFHumanPawn(Instigator) != none)
		KFHumanPawn(Instigator).SetAiming(false);

	bAimingRifle = false;
	bIsReloading = false;
	bDualReloadAfterSightHip = false;
	IdleAnim = default.IdleAnim;

	bResumeReload = bReloadResumePending;

	if (ClientState == WS_Hidden || ClientGrenadeState == GN_BringUp || KFPawn(Instigator).bIsQuickHealing > 0)
	{
		class'BUtil'.static.PlayFullSound(self, PulloutSound, true);

		ClientPlayForceFeedback(SelectForce);

		if (Instigator.IsLocallyControlled())
		{
			if ((Mesh != none) && bResumeReload && ClientGrenadeState != GN_BringUp && KFPawn(Instigator).bIsQuickHealing <= 0)
			{
				if (bAltReloadResumePending && WeaponReloadAltResumeAnimation != '' && HasAnim(WeaponReloadAltResumeAnimation))
				{
					bReloadResumePlaying = true;
					PlayAnim(WeaponReloadAltResumeAnimation, 1.0, 0.0);
					bPlayingBringUpAnim = true;
					bAltReloadResumePending = false;
				}
				else if (BallisticReloadStage == 2 && WeaponReloadResumeAnimation2 != '' && HasAnim(WeaponReloadResumeAnimation2))
				{
					bReloadResumePlaying = true;
					PlayAnim(WeaponReloadResumeAnimation2, 1.0, 0.0);
					bPlayingBringUpAnim = true;
				}
				else if (WeaponReloadResumeAnimation != '' && HasAnim(WeaponReloadResumeAnimation))
				{
					bReloadResumePlaying = true;
					PlayAnim(WeaponReloadResumeAnimation, 1.0, 0.0);
					bPlayingBringUpAnim = true;
				}
			}
			else if ((Mesh != none) && HasAnim(SelectAnim))
			{
				if (ClientGrenadeState == GN_BringUp || KFPawn(Instigator).bIsQuickHealing > 0)
				{
					PlayAnim(SelectAnim, SelectAnimRate * (BringUpTime / QuickBringUpTime), 0.0);
				}
				else
				{
					PlayAnim(SelectAnim, SelectAnimRate, 0.0);
				}

				bPlayingBringUpAnim = true;
			}
		}

		ClientState = WS_BringUp;

		if (ClientGrenadeState == GN_BringUp || KFPawn(Instigator).bIsQuickHealing > 0)
		{
			ClientGrenadeState = GN_None;
		}
		else if (bResumeReload)
		{
			bReloadResumePending = false;
		}

		if (!bPlayingBringUpAnim)
		{
			for (Mode = 0; Mode < NUM_FIRE_MODES; Mode++)
				FireMode[Mode].InitEffects();

			PlayIdle();
			ClientState = WS_ReadyToFire;
		}
	}

	for (Mode = 0; Mode < NUM_FIRE_MODES; Mode++)
	{
		FireMode[Mode].bIsFiring = false;
		FireMode[Mode].HoldTime = 0.0;
		FireMode[Mode].bServerDelayStartFire = false;
		FireMode[Mode].bServerDelayStopFire = false;
		FireMode[Mode].bInstantStop = false;
	}

	if ((PrevWeapon != none) && PrevWeapon.HasAmmo() && !PrevWeapon.bNoVoluntarySwitch)
		OldWeapon = PrevWeapon;
	else
		OldWeapon = none;

	if (SightFX == none && SightFXClass != none)
	{
		SightFX = Spawn(SightFXClass);

		if (SightFX != none)
		{
			AttachToBone(SightFX, SightFXBone);
		}
	}

	if (bDualWeapon && LeftSightFX == none && LeftSightFXClass != none)
	{
		LeftSightFX = Spawn(LeftSightFXClass);

		if (LeftSightFX != none)
		{
			AttachToBone(LeftSightFX, LeftSightFXBone);
		}
	}	
	
	TryPendingLaserToggle();

	RestoreWeaponModeMemory();

	bWeaponModeMemoryRestorePending = true;
}

simulated function Timer()
{
	if (ClientState == WS_BringUp)
		return;

	Super.Timer();
}

simulated function DoAltFire()
{
}

simulated function bool StartAltFire(int InputMode)
{
    local BallisticShotgunFire AltFire;
    local BallisticShotgunFire PrimaryFire;
    local bool Result;

    if (!bAltLoaded || bAltFirePlaying)
        return false;

    if (ClientState == WS_BringUp)
        return false;

    if (bIsReloading || bBallisticReload || bBallisticReloadClipIn || bShovelReload)
        return false;

    AltFire = BallisticShotgunFire(FireMode[InputMode]);
    PrimaryFire = BallisticShotgunFire(FireMode[0]);

    if (AltFire == None)
        return false;

    AltFire.bAltFire = true;

    if (PrimaryFire != None)
        PrimaryFire.bAltFire = true;

    bAltFirePlaying = true;

    Result = Super.StartFire(InputMode);

    if (AltFire != None)
        AltFire.bAltFire = false;

    if (PrimaryFire != None && PrimaryFire != AltFire)
        PrimaryFire.bAltFire = false;

    if (Result)
        CancelMeleeHold();
    else
        bAltFirePlaying = false;

    return Result;
}

simulated function bool StartFire(int Mode)
{
	local bool RetVal;
	local bool bAutoReloadStart;

	if (ClientState == WS_BringUp)
		return false;
		
	if (bAltFirePlaying)
		return false;
		
	if (bAltLoadPlaying)
		return false;

	if (bBallisticAltReload)
		return false;

	if (bShovelReload)
	{
		if (Level.TimeSeconds < ShovelReloadFireBlockTime)
			return false;
		
		bShovelReloadStopRequested = true;

		if (Role < ROLE_Authority)
			ServerCancelShovelReload();

		return false;
	}

	if (bAltLoaded)
	{
		if (Mode == 0 && MagAmmoRemaining < 1 && AltAmmoLoaded > 0)
		{
			DoAltFire();
			return true;
		}

		return StartAltFire(Mode);
	}
	
	if (Mode == 1 && bAltLoadEnabled)
		return StartAltLoad();
	
	if (Mode == 1 && bAutoAltReloadOnEmpty && AltAmmoLoaded <= 0 && AllowAltReload())
	{
		ReloadAlt();
		return true;
	}

	if (Mode == 1 && (bIsReloading || bBallisticReload || bBallisticReloadClipIn))
		return false;

	if (bIsReloading || bBallisticReload || bBallisticReloadClipIn)
		return false;

	bAutoReloadStart = false;

	if (Mode == 0 && MagAmmoRemaining < 1 && BallisticMeleeFire(FireMode[Mode]) == None)
	{
		if (bModeZeroCanDryFire)
		{
			if (!bIsReloading)
			{
				if (FireMode[0].NextFireTime <= Level.TimeSeconds)
				{
					if (AllowReload())
						bAutoReloadStart = true;
				}
			}
		}

		if (!bAutoReloadStart)
			return false;
	}

	if (bAutoReloadStart)
		bSuppressStartFireReloadInterrupt = true;

	if (Role < ROLE_Authority && Instigator != None && Instigator.IsLocallyControlled() && Mode == 0 && !FireMode[Mode].bIsFiring)
	{
		if (BallisticInstantFire(FireMode[Mode]) != None)
			BallisticInstantFire(FireMode[Mode]).ClientStartAmmo = MagAmmoRemaining;
		else if (BallisticShotgunFire(FireMode[Mode]) != None)
			BallisticShotgunFire(FireMode[Mode]).ClientStartAmmo = MagAmmoRemaining;
	}
	
	// Wilson alternate-fire ammo snapshot
	if (Role < ROLE_Authority && Instigator != None && Instigator.IsLocallyControlled() && Mode == 1 && !FireMode[Mode].bIsFiring)
	{
		if (BallisticShotgunFire(FireMode[Mode]) != None)
			BallisticShotgunFire(FireMode[Mode]).ClientStartAmmo = AltAmmoLoaded;
	}

	RetVal = Super.StartFire(Mode);

	if (bAutoReloadStart)
		bSuppressStartFireReloadInterrupt = false;

	if (RetVal)
	{
		CancelMeleeHold();
		
		if (Mode == 0 && ForceZoomOutOnFireTime > 0)
			ForceZoomOutTime = Level.TimeSeconds + ForceZoomOutOnFireTime;
		else if (Mode == 1 && ForceZoomOutOnAltFireTime > 0)
			ForceZoomOutTime = Level.TimeSeconds + ForceZoomOutOnAltFireTime;

		NumClicks = 0;

		if (!bAutoReloadStart)
			InterruptReload();
	}

	return RetVal;
}

simulated function bool PutDown()
{
	local bool bResult;

	bPuttingDown = true;

	if (bAltLoadPlaying)
	{
		bAltLoadPlaying = false;

		if (bAltLoaded && AltLoadedWeaponMode < WeaponModes.Length)
			SetWeaponModeDirect(AltLoadedWeaponMode);
	}
	else if (bAltLoaded && AltLoadedWeaponMode < WeaponModes.Length)
	{
		SetWeaponModeDirect(AltLoadedWeaponMode);
	}
	
	ResetDualFireAnimationChannels();

	//=========================================================================
	// RELOAD
	//=========================================================================
	// Shovel reloads are cancelled when the weapon is lowered.
	// They do not use the normal reload-resume system.

	if (bShovelReload)
	{
		bShovelReload = false;
		bShovelReloadCancelRequested = false;
		bShovelReloadEndRequested = false;
		bShovelReloadStopRequested = false;
		bShovelReloadLooping = false;
		CurrentShovelLoadAmount = 0;

		bBallisticReload = false;
		bBallisticReloadClipIn = false;
		bIsReloading = false;
	}
	else if (bBallisticAltReload)
	{
		bReloadResumePending = true;
		bAltReloadResumePending = true;
		bBallisticAltReload = false;
		bIsReloading = false;
		bBallisticReloadClipIn = false;
	}
	else if (bIsReloading || bBallisticReload || bBallisticReloadClipIn)
	{
		if (bBallisticClipOut)
			bReloadResumePending = true;
		else
			bReloadResumePending = false;

		bBallisticReload = false;
		bBallisticReloadClipIn = false;
		bIsReloading = false;
	}

	//=========================================================================
	// MELEE
	//=========================================================================

	if (MeleeFireMode != none)
	{
		MeleeFireMode.bIsFiring = false;
		MeleeFireMode.HoldTime = 0.0;
		MeleeFireMode.HoldStartTime = 0.0;
	}

	MeleeState = MS_None;
	MeleeHoldTime = 0.0;

	//=========================================================================
	// EFFECTS
	//=========================================================================

	if (SightFX != none)
	{
		SightFX.Destroy();
		SightFX = none;
	}

	if (LeftSightFX != none)
	{
		LeftSightFX.Destroy();
		LeftSightFX = none;
	}

	if (AltThirdPersonActor != none)
	{
		AltThirdPersonActor.Destroy();
		AltThirdPersonActor = none;
	}

	bResult = Super.PutDown();
	
	if (bResult && bIsVenting)
		ClearVenting();

	if (bResult && bHasLaser)
	{
		bSilentLaserOff = true;
		ServerSetLaserOff();

		bLaserOn = false;
		bLaserToggleInProgress = false;
		LaserToggleActiveAnim = '';

		if (FlashLight != None)
			FlashLight.bHasLight = false;

		ClientSwitchLaser();
	}

	if (bResult && !bSkipPutAwaySound)
		class'BUtil'.static.PlayFullSound(self, PutAwaySound);

	bSkipPutAwaySound = false;
	bPuttingDown = false;

	return bResult;
}

function ServerRequestAutoReload()
{
    if (bShovelReload || bBallisticReload || bIsReloading)
    {
        return;
    }

    if (AllowReload())
    {
        ReloadMeNow();
        return;
    }

    NumClicks++;
}


//=============================================================================
// Scope Code
//=============================================================================

simulated function InitializeScope()
{
    if (!bScoped)
        return;

    if (ScopeScriptedTexture == none)
    {
        ScopeScriptedTexture = ScriptedTexture(Level.ObjectPool.AllocateObject(class'ScriptedTexture'));

        if (ScopeScriptedTexture != none)
        {
            ScopeScriptedTexture.FallbackMaterial = ScopeFallbackMaterial;

            if (ScopeTextureSizeHigh > 0)
                ScopeScriptedTexture.SetSize(ScopeTextureSizeHigh, ScopeTextureSizeHigh);
            else
                ScopeScriptedTexture.SetSize(ScopeTextureSize, ScopeTextureSize);

            ScopeScriptedTexture.Client = self;
        }
    }

    if (ScopeScriptedCombiner == none)
    {
        ScopeScriptedCombiner = Combiner(Level.ObjectPool.AllocateObject(class'Combiner'));

        if (ScopeScriptedCombiner != none)
        {
            ScopeScriptedCombiner.Material1 = ScopeMaskMaterial;
            ScopeScriptedCombiner.Material2 = ScopeScriptedTexture;
            ScopeScriptedCombiner.FallbackMaterial = ScopeFallbackMaterial;
            ScopeScriptedCombiner.CombineOperation = CO_Multiply;
            ScopeScriptedCombiner.AlphaOperation = AO_Use_Mask;
        }
    }

    if (ScopeScriptedShader == none)
    {
        ScopeScriptedShader = Shader(Level.ObjectPool.AllocateObject(class'Shader'));

        if (ScopeScriptedShader != none)
        {
            ScopeScriptedShader.Diffuse = ScopeScriptedCombiner;
            ScopeScriptedShader.SelfIllumination = ScopeScriptedCombiner;
            ScopeScriptedShader.FallbackMaterial = ScopeFallbackMaterial;
        }
    }
}

simulated event RenderTexture(ScriptedTexture Tex)
{
    local rotator RollMod;
    local float PortalFOV;

    if (!bScoped || Instigator == none || Tex == none || Tex.Client == none)
        return;

    PortalFOV = ScopePortalFOV;

    if (ScopePortalFOVHigh > 0.0)
        PortalFOV = ScopePortalFOVHigh;

    RollMod = Instigator.GetViewRotation();

    if (Owner != none)
        Tex.DrawPortal(0, 0, Tex.USize, Tex.VSize, Owner, (Instigator.Location + Instigator.EyePosition()), RollMod, PortalFOV);
}

simulated function bool ShouldDrawPortal()
{
    return bScoped && bAimingRifle &&
        (KFScopeDetail == KF_ModelScope || KFScopeDetail == KF_ModelScopeHigh);
}

simulated function AdjustIngameScope()
{
    local PlayerController PC;

    if (!bScoped || Instigator == None)
        return;

    ZoomedDisplayFOV = CalcFOVForAspectRatio(ScopeZoomedDisplayFOV);
    ZoomedDisplayFOVHigh = CalcFOVForAspectRatio(ScopeZoomedDisplayFOVHigh);

    if (ScopeZoomedDisplayFOVHigh > 0.0)
        ZoomedDisplayFOV = ZoomedDisplayFOVHigh;

    PC = PlayerController(Instigator.Controller);

    switch (KFScopeDetail)
    {
        case KF_ModelScope:
            if (bAimingRifle)
                DisplayFOV = ZoomedDisplayFOV;

            if (PC != None && bAimingRifle && PC.DesiredFOV == PlayerIronSightFOV)
            {
                if (Level.NetMode != NM_DedicatedServer && KFPlayerController(PC) != None)
                    KFPlayerController(PC).TransitionFOV(KFPlayerController(PC).DefaultFOV, 0.0);
            }
            break;

        case KF_TextureScope:
            if (bAimingRifle)
                DisplayFOV = ZoomedDisplayFOV;
            break;

        case KF_ModelScopeHigh:
            if (bAimingRifle)
            {
                if (ScopeZoomedDisplayFOVHigh > 0.0)
                    DisplayFOV = ZoomedDisplayFOVHigh;
                else
                    DisplayFOV = ZoomedDisplayFOV;
            }
            break;
    }
}

simulated event OnZoomInFinished()
{
    Super.OnZoomInFinished();

    if (bScoped && KFScopeDetail == KF_TextureScope &&
        Level.NetMode != NM_DedicatedServer &&
        Instigator != None &&
        KFPlayerController(Instigator.Controller) != None)
    {
        KFPlayerController(Instigator.Controller).TransitionFOV(PlayerIronSightFOV, 0.0);
    }
}

simulated function SetScopeBlendColor(Canvas C)
{
    local byte Val;
    local Color Clr;
    local Color Fog;

    Clr.R = 255;
    Clr.G = 255;
    Clr.B = 255;
    Clr.A = 255;

    if (Instigator != None && Instigator.Region.Zone != None &&
        Instigator.Region.Zone.bDistanceFog)
    {
        Fog = Instigator.Region.Zone.DistanceFogColor;
        Val = Max(Fog.R, Fog.G);
        Val = Max(Val, Fog.B);

        if (Val > 128)
        {
            Val -= 128;
            Clr.R -= Val;
            Clr.G -= Val;
            Clr.B -= Val;
        }
    }

    C.DrawColor = Clr;
}

simulated function float ClampWeaponInertia(float Value, float Limit)
{
    return FMax(-Limit, FMin(Value, Limit));
}

simulated function UpdateInertiaSpring(out float Current, out float CurrentVelocity, float Target, float SpringStrength, float Damping, float DeltaTime)
{
    local float Omega;
    local float SpringAccel;
    local float StepTime;
    local int Steps, i;

    if (DeltaTime <= 0.0 || SpringStrength <= 0.0)
        return;

    // Critical damping: removes overshoot and bouncing.
    Omega = 2.0 * Sqrt(SpringStrength);

    // Subdivide the update for stability at higher spring strengths.
    Steps = int(DeltaTime / 0.005) + 1;
    StepTime = DeltaTime / float(Steps);

    for (i = 0; i < Steps; i++)
    {
        SpringAccel = (Target - Current) * SpringStrength
                    - (Omega * CurrentVelocity);

        CurrentVelocity += SpringAccel * StepTime;
        Current += CurrentVelocity * StepTime;
    }

    // Settle completely when sufficiently close to the target.
    if (Abs(Target - Current) < 0.01 && Abs(CurrentVelocity) < 0.05)
    {
        Current = Target;
        CurrentVelocity = 0.0;
    }
}

simulated event RenderOverlays(Canvas Canvas)
{
    local int M;
    local PlayerController PC;
    local vector ScopeDrawOffset;
    local rotator ViewRotation;
    local float DeltaTime;
    local float CurrentTime;
    local vector WeaponDrawLocation;
    local vector PivotLocation;
    local vector PivotOffset;
    local rotator BaseRotation;
    local rotator FinalRotation;
    local coords PivotCoords;
	local vector SightWorldOffset;

    if (Instigator == None)
        return;

    PC = PlayerController(Instigator.Controller);

    if (PC == None)
        return;

    if (Hand < -1.0 || Hand > 1.0)
        return;

    //=============================================================================
    // WEAPON INERTIA
    //=============================================================================

    ViewRotation = Instigator.GetViewRotation();

    if (bWeaponInertiaEnabled)
    {
        CurrentTime = Level.TimeSeconds;

        if (!bWeaponInertiaInitialized)
        {
            bWeaponInertiaInitialized = True;
            WeaponInertiaLastUpdateTime = CurrentTime;
            WeaponInertiaLastViewRotation = ViewRotation;
        }
        else
        {
            DeltaTime = CurrentTime - WeaponInertiaLastUpdateTime;
            WeaponInertiaLastUpdateTime = CurrentTime;

            // Prevent large jumps after weapon inactivity or frame stalls.
            if (DeltaTime > 0.1)
            {
                DeltaTime = 0.0;
                WeaponInertiaLastViewRotation = ViewRotation;
            }
            else
            {
                DeltaTime = FMin(DeltaTime, 0.05);
            }

            if (DeltaTime > 0.0)
                UpdateWeaponInertia(ViewRotation, DeltaTime);
        }
    }
    else
    {
        WeaponInertiaWorldOffset = vect(0,0,0);
        WeaponInertiaRotation = rot(0,0,0);
    }

    //=============================================================================
    // Scope
    //=============================================================================

    if (bScoped && (ScopeScriptedTexture == None || ScopeScriptedCombiner == None || ScopeScriptedShader == None))
    {
        InitializeScope();
        AdjustIngameScope();
    }

    Canvas.DrawActor(None, false, true);

    for (M = 0; M < NUM_FIRE_MODES; M++)
    {
        if (FireMode[M] != None)
            FireMode[M].DrawMuzzleFlash(Canvas);
    }

    WeaponDrawLocation = Instigator.Location + Instigator.CalcDrawOffset(self) + WeaponInertiaWorldOffset;
	
	SightWorldOffset = (SightOffset * SightOffsetAlpha) >> ViewRotation;
	WeaponDrawLocation += SightWorldOffset;

    BaseRotation = ViewRotation + ZoomRotInterp;

	// Blend sight rotation with the existing ADS transition.
	BaseRotation.Pitch += int(SightRotation.Pitch * SightOffsetAlpha);
	BaseRotation.Yaw   += int(SightRotation.Yaw   * SightOffsetAlpha);
	BaseRotation.Roll  += int(SightRotation.Roll  * SightOffsetAlpha);

	FinalRotation = BaseRotation + WeaponInertiaRotation;

    //=============================================================================
    // WEAPON INERTIA PIVOT
    //=============================================================================

    if (!bDualWeapon && WeaponInertiaPivotBone != '' && WeaponInertiaRotation != rot(0,0,0))
	{
		SetLocation(WeaponDrawLocation);
		SetRotation(BaseRotation);

		PivotCoords = GetBoneCoords(WeaponInertiaPivotBone);
		PivotLocation = PivotCoords.Origin;

		SetRotation(FinalRotation);

		PivotCoords = GetBoneCoords(WeaponInertiaPivotBone);
		PivotOffset = PivotCoords.Origin - PivotLocation;

		// Blend pivot compensation with the ADS transition.
		PivotOffset *= SightOffsetAlpha;

		SetLocation(WeaponDrawLocation + PivotOffset);
	}
	else
	{
		SetLocation(WeaponDrawLocation);
		SetRotation(FinalRotation);
	}

    PreDrawFPWeapon();

    if (bScoped && bAimingRifle &&
        (KFScopeDetail == KF_ModelScope || KFScopeDetail == KF_ModelScopeHigh) &&
        ScopeScriptedTexture != None && ScopeScriptedShader != None)
    {
        if (ShouldDrawPortal())
        {
            Skins[ScopeLensMaterialID] = ScopeScriptedShader;
            ScopeScriptedTexture.Client = self;
            ScopeScriptedTexture.Revision = ScopeScriptedTexture.Revision + 1;
        }

        if (!bBWThirdPersonCamera)
        {
            bDrawingFirstPerson = true;

            if (KFScopeDetail == KF_ModelScopeHigh)
			{
				ScopeDrawOffset = Instigator.CalcZoomedDrawOffset(self) + ScopeViewOffsetHigh;
				ScopeDrawOffset += SightWorldOffset;
			}
			else
			{
				ScopeDrawOffset = Instigator.CalcZoomedDrawOffset(self) + ScopeViewOffset;
				ScopeDrawOffset += SightWorldOffset;
			}

            Canvas.DrawBoundActor(self, false, false, DisplayFOV, PC.Rotation, WeaponInertiaRotation, ScopeDrawOffset);

            bDrawingFirstPerson = false;
        }
    }
    else if (bScoped && ScopeTextureOverlay != None &&
        KFScopeDetail == KF_TextureScope &&
        PC.DesiredFOV == PlayerIronSightFOV && bAimingRifle)
    {
        if (!bBWThirdPersonCamera)
        {
            Skins[ScopeLensMaterialID] = ScopeFallbackMaterial;

            SetScopeBlendColor(Canvas);

            Canvas.Style = ERenderStyle.STY_Normal;

            Canvas.SetPos(0, 0);
            Canvas.DrawTile(ScopeTextureOverlay, (Canvas.SizeX - Canvas.SizeY) / 2, Canvas.SizeY, 0.0, 0.0, 8, 8);

            Canvas.SetPos(Canvas.SizeX, 0);
            Canvas.DrawTile(ScopeTextureOverlay, -(Canvas.SizeX - Canvas.SizeY) / 2, Canvas.SizeY, 0.0, 0.0, 8, 8);

            Canvas.Style = 255;
            Canvas.SetPos((Canvas.SizeX - Canvas.SizeY) / 2, 0);
            Canvas.DrawTile(ScopeTextureOverlay, Canvas.SizeY, Canvas.SizeY, 0.0, 0.0, 1024, 1024);
        }
    }
    else
    {
        if (bScoped)
            Skins[ScopeLensMaterialID] = ScopeFallbackMaterial;

        if (!bBWThirdPersonCamera)
        {
            bDrawingFirstPerson = true;

            Canvas.DrawActor(self, false, false, DisplayFOV);

            bDrawingFirstPerson = false;
        }
    }

    DrawFPBrass(Canvas);
}

simulated function bool UsesModelScope()
{
    return bScoped && (KFScopeDetail == KF_ModelScope || KFScopeDetail == KF_ModelScopeHigh);
}

//=============================================================================
// Inertia
//=============================================================================

simulated function UpdateWeaponInertia(rotator ViewRotation, float DeltaTime)
{
	local rotator ViewDelta, MoveRotation;
    local vector ForwardAxis, RightAxis, UpAxis;

    local float MassScale, AimScale;
    local float SpringStrength;

    local float ForwardSpeed, SideSpeed;

    local float TargetYaw, TargetPitch, TargetRoll;
    local float TargetMoveX, TargetMoveY;

    if (Instigator == None || DeltaTime <= 0.0)
        return;

    // Weight scaling. Default weapon weight is 4.
    MassScale = FMax(0.5, Weight / 4.0);

    // Reduce inertia considerably while aiming.
    AimScale = 1.0;

    if (bAimingRifle)
		AimScale = WeaponInertiaADSScale;

    // Heavier weapons respond more slowly.
    SpringStrength = WeaponInertiaSpringStrength / MassScale;

	if (bAimingRifle)
		SpringStrength *= 16.0;

    // Calculate camera movement.
    ViewDelta = Normalize(ViewRotation - WeaponInertiaLastViewRotation);

    TargetYaw = -(float(ViewDelta.Yaw) / DeltaTime) * WeaponInertiaLookTime;
    TargetPitch = -(float(ViewDelta.Pitch) / DeltaTime) * WeaponInertiaLookTime;

    TargetYaw = ClampWeaponInertia(TargetYaw * MassScale * AimScale, WeaponInertiaMaxYaw);
    TargetPitch = ClampWeaponInertia(TargetPitch * MassScale * AimScale, WeaponInertiaMaxPitch);

    // Calculate horizontal movement relative to player view.
    MoveRotation = ViewRotation;
    MoveRotation.Pitch = 0;
    MoveRotation.Roll = 0;

    // Avoid the zero-rotation GetAxes edge case.
    if (MoveRotation.Yaw == 0)
        MoveRotation.Yaw = 1;

    GetAxes(MoveRotation, ForwardAxis, RightAxis, UpAxis);

    ForwardSpeed = Instigator.Velocity dot ForwardAxis;
    SideSpeed = Instigator.Velocity dot RightAxis;

    // Weapon moves opposite to player movement.
    TargetMoveX = -ForwardSpeed * WeaponInertiaMoveScale * MassScale * AimScale;
    TargetMoveY = -SideSpeed * WeaponInertiaMoveScale * MassScale * AimScale;

    TargetMoveX = ClampWeaponInertia(TargetMoveX, WeaponInertiaMaxMoveOffset);
    TargetMoveY = ClampWeaponInertia(TargetMoveY, WeaponInertiaMaxMoveOffset);

    // Strafing also produces a slight weapon roll.
    TargetRoll = -SideSpeed * WeaponInertiaMoveRollScale * MassScale * AimScale;
    TargetRoll = ClampWeaponInertia(TargetRoll, WeaponInertiaMaxRoll);

    // Rotational spring.
    UpdateInertiaSpring(WeaponInertiaYaw, WeaponInertiaYawVelocity, TargetYaw, SpringStrength, WeaponInertiaSpringDamping, DeltaTime);
    UpdateInertiaSpring(WeaponInertiaPitch, WeaponInertiaPitchVelocity, TargetPitch, SpringStrength, WeaponInertiaSpringDamping, DeltaTime);
    UpdateInertiaSpring(WeaponInertiaRoll, WeaponInertiaRollVelocity, TargetRoll, SpringStrength, WeaponInertiaSpringDamping, DeltaTime);

    // Positional spring.
    UpdateInertiaSpring(WeaponInertiaMoveX, WeaponInertiaMoveXVelocity, TargetMoveX, SpringStrength, WeaponInertiaSpringDamping, DeltaTime);
    UpdateInertiaSpring(WeaponInertiaMoveY, WeaponInertiaMoveYVelocity, TargetMoveY, SpringStrength, WeaponInertiaSpringDamping, DeltaTime);

    // Build final rotation.
    WeaponInertiaRotation.Pitch = WeaponInertiaPitch;
    WeaponInertiaRotation.Yaw = WeaponInertiaYaw;
    WeaponInertiaRotation.Roll = WeaponInertiaRoll;

    // Convert local movement offsets into world space.
    WeaponInertiaWorldOffset =
        (ForwardAxis * WeaponInertiaMoveX) +
        (RightAxis * WeaponInertiaMoveY);

    WeaponInertiaLastViewRotation = ViewRotation;
}


//=============================================================================
// ANIMATION END
//=============================================================================

simulated function AnimEnd(int Channel)
{
	local name AnimName;
	local float Frame;
	local float Rate;
	local int Mode;
	local int ShovelReloadTargetCapacity;

	//=============================================================================
	// Dual Fire Animation Channels
	//=============================================================================

	if (Channel == DualFireLeftChannel)
	{
		bDualFireLeftPlaying = false;
		AnimBlendParams(DualFireLeftChannel, 0.0, 0.2, 0.0, DualFireLeftBone);
		return;
	}

	if (Channel == DualFireRightChannel)
	{
		bDualFireRightPlaying = false;
		AnimBlendParams(DualFireRightChannel, 0.0, 0.2, 0.0, DualFireRightBone);
		return;
	}
	
	//=============================================================================
	// Original Weapon Animation Channel
	//=============================================================================

	if (Channel == 0)
	{
		GetAnimParams(0, AnimName, Frame, Rate);
		
		//=============================================================================
		// DUAL WEAPON ADS RELOAD
		//=============================================================================

		if (bDualReloadAfterSightHip &&
			SightHipAnim != '' &&
			AnimName == SightHipAnim)
		{
			bDualReloadAfterSightHip = false;

			ReloadMeNow();
			return;
		}
		
		//=============================================================================
		// Laser Toggle
		//=============================================================================

		if (LaserToggleAnim != '' && AnimName == LaserToggleAnim)
		{
			bLaserToggleInProgress = false;
			LaserToggleActiveAnim = '';

			if (Role < ROLE_Authority)
				ServerEndLaserToggle();

			PlayIdle();
			return;
		}

		//=============================================================================
		// Alternate Shell Load
		//=============================================================================

		if (bAltLoadPlaying && AnimName == AltLoadAnimation)
		{
			bAltLoadPlaying = false;
			PlayIdle();
			return;
		}

		//=============================================================================
		// Alternate Fire
		//=============================================================================

		if (bAltFirePlaying && (AnimName == AltFireAnimation || AnimName == FireMode[0].FireAnim || AnimName == 'FireEmpty'))
		{
			bAltFirePlaying = false;
			PlayIdle();
			return;
		}

		//=============================================================================
		// Shovel Reload
		//=============================================================================

		if (bShovelReload)
		{
			if (AnimName == GetShovelReloadStartAnimation())
			{
				PlayShovelReloadLoopAnimation();
				return;
			}

			if (AnimName == GetShovelReloadLoopAnimation())
			{
				ShovelReloadTargetCapacity = MagCapacity;

				if (ShovelReloadMode == 0 && bShovelReloadEmptyStart)
					ShovelReloadTargetCapacity = ShovelReloadNormalCapacity;

				if (bShovelReloadEndRequested ||
					(ShovelReloadMode == 0 && MagAmmoRemaining >= ShovelReloadTargetCapacity))
				{
					bShovelReloadEndRequested = false;
					bShovelReloadLooping = false;
					PlayShovelReloadEndAnimation();
				}
				else
				{
					PlayShovelReloadLoopAnimation();
				}

				return;
			}

			if (AnimName == GetShovelReloadEndAnimation())
			{
				bShovelReload = false;
				bShovelReloadLooping = false;
				bShovelReloadCancelRequested = false;
				bShovelReloadEndRequested = false;
				bIsReloading = false;
				bBallisticReload = false;
				bBallisticReloadClipIn = false;
				bReloadResumePending = false;

				UpdateMagCapacity(Instigator.PlayerReplicationInfo);

				PlayIdle();
				return;
			}
		}

		if (bBallisticAltReload && AnimName == WeaponReloadAltAnimation)
		{
			bBallisticAltReload = false;
			bBallisticReloadClipIn = false;
			BallisticReloadStage = 0;
		}

		if (bReloadResumePlaying &&
			(AnimName == WeaponReloadResumeAnimation ||
				AnimName == WeaponReloadResumeAnimation2 ||
				AnimName == WeaponReloadAltResumeAnimation))
		{
			bReloadResumePlaying = false;
			bBallisticReloadClipIn = false;
		}

		if (bIsReloading &&
			(AnimName == ReloadAnim ||
				AnimName == WeaponReloadResumeAnimation ||
				AnimName == WeaponReloadResumeAnimation2 ||
				AnimName == WeaponReloadAltResumeAnimation))
		{
			if (Role < ROLE_Authority)
				ServerReloadAnimationFinished();

			bIsReloading = false;
			bReloadEffectDone = false;
			bReloadResumePending = false;
			bBallisticReloadClipIn = false;
			BallisticReloadStage = 0;
		}

		if (bIsReloading)
			return;

		if (MeleeState == MS_Strike || MeleeState == MS_StrikePending)
			MeleeStrikeFinished();

		if (MeleeState == MS_Held)
			return;

		if (ClientState == WS_BringUp &&
            (AnimName == SelectAnim ||
                AnimName == WeaponReloadResumeAnimation ||
                AnimName == WeaponReloadResumeAnimation2 ||
                AnimName == WeaponReloadAltResumeAnimation))
        {
            for (Mode = 0; Mode < NUM_FIRE_MODES; Mode++)
                FireMode[Mode].InitEffects();

            PlayIdle();
            ClientState = WS_ReadyToFire;

            TryPendingLaserToggle();

            return;
        }
	}

	if (bIsReloading)
		return;

	Super.AnimEnd(Channel);
	CheckPendingMelee();
}


//=============================================================================
// CLEANUP
//=============================================================================

simulated function Destroyed()
{
    if (bIsVenting)
		ClearVenting();
	
	if (ScopeScriptedTexture != none)
    {
        ScopeScriptedTexture.Client = none;
        Level.ObjectPool.FreeObject(ScopeScriptedTexture);
        ScopeScriptedTexture = none;
    }

    if (ScopeScriptedCombiner != none)
    {
        ScopeScriptedCombiner.Material2 = none;
        Level.ObjectPool.FreeObject(ScopeScriptedCombiner);
        ScopeScriptedCombiner = none;
    }

    if (ScopeScriptedShader != none)
    {
        ScopeScriptedShader.Diffuse = none;
        ScopeScriptedShader.SelfIllumination = none;
        Level.ObjectPool.FreeObject(ScopeScriptedShader);
        ScopeScriptedShader = none;
    }

	if (SightFX != None)
	{
		SightFX.Destroy();
		SightFX = None;
	}

	if (LeftSightFX != None)
	{
		LeftSightFX.Destroy();
		LeftSightFX = None;
	}
	
	if (AltThirdPersonActor != None)
	{
		AltThirdPersonActor.Destroy();
		AltThirdPersonActor = None;
	}

    Super.Destroyed();
}

defaultproperties
{
	ClipHitSound=(Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
    ClipOutSound=(Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
    ClipInSound=(Volume=1.000000,Radius=24.000000,Slot=SLOT_Misc,Pitch=1.000000,bAtten=True)
	CockSound=(Volume=1.000000,Radius=24.000000,Slot=SLOT_Misc,Pitch=1.000000,bAtten=True)
	SlideInSound=(Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
	SlideOutSound=(Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
	PulloutSound=(Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
    PutAwaySound=(Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
	HandSound=(Sound=SoundGroup'BWKF_Core_SN.Misc.hand',Volume=1.000000,Radius=24.000000,Slot=SLOT_Misc,Pitch=1.000000,bAtten=True)
	
	ShellAltInSound=(Volume=1.000000,Radius=24.000000,Slot=SLOT_Misc,Pitch=1.000000,bAtten=True)
	ClipInLargeSound=(Volume=1.000000,Radius=24.000000,Slot=SLOT_Misc,Pitch=1.000000,bAtten=True)
	
	ClipOutAltSound=(Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
	ClipInAltSound=(Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
	
	WeaponModes(0)=(ModeName="Semi",ModeID="WM_SemiAuto",Value=1.000000)
    WeaponModes(1)=(ModeName="Burst",ModeID="WM_Burst",Value=3.000000)
    WeaponModes(2)=(ModeName="Auto",ModeID="WM_FullAuto")
	CurrentWeaponMode=0
	
	AltLoadedWeaponMode=255
	AltLoadedReturnWeaponMode=0
	
	AltLoadAnimation="LoadAlt"
	AltFireAnimation="FireAlt"
	bAltLoadEnabled=False

	SleeveNum=500
    BWSleeveTexture=Shader'BWKF_Core_T.HandRig.Hands-Shiny'
	InvisibleSleeveTexture=Texture'BWKF_Core_T.Misc.Invisible'
	
	AmmoIcon=Texture'KillingFloorHUD.HUD.Hud_Bullets'
    ReserveAmmoIcon=Texture'KillingFloorHUD.HUD.Hud_Ammo_Clip'
    AltAmmoIcon=Texture'KillingFloor2HUD.HUD.Hud_M79'
	
	IdleAimAnim=SightIdle
	ReloadRate=2.0
	ReloadAnim="Reload"
	ReloadAnimRate=1.000000
	WeaponReloadResumeAnimation="ReloadResume"
	WeaponReloadResumeAnimation2="ReloadResumeLeft"
	WeaponReloadAltAnimation="ReloadAlt"
	WeaponReloadAltResumeAnimation="ReloadAltResume"
	AltFireAnimLeft='FireLeftAlt'
	AltFireAnimRight='FireRightAlt'
	AltSightFireAnimLeft='SightFireLeftAlt'
	AltSightFireAnimRight='SightFireRightAlt'
	SelectAnim="Pullout"
    SelectAnimRate=1.0
	PutDownAnim="Putaway"
	Weight=4.000000
	Description="This is a BW weapon."
	BobDamping=6.000000
	bHasAimingMode=true
	bTorchEnabled=false
	bPlusOne=False
	
	PlayerViewOffset=(X=0.000000,Y=0.000000,Z=0.000000)
	
	DualFireLeftBone="RootLeft"
	DualFireRightBone="RootRight"
	
	DisplayFOV=70.0
    StandardDisplayFOV=70.0
    PlayerIronSightFOV=70
    ZoomedDisplayFOV=40
	PlayerViewPivot=(Yaw=32768)
	SightOffset=(X=0.0,Y=0.0,Z=0.0)
	
	ActiveMeleeFireMode=255
	bShowAltAmmoChamber=False
	//Dual Weapon Props
	bDualWeapon=False
	FlashBoneRight="Tip"
	FlashBoneLeft="Tip-2"
	AltFlashBoneRight="Tip2"
	AltFlashBoneLeft="Tip2-2"
	FireAnimRight="FireRight"
	FireAnimLeft="FireLeft"
	SightFireAnimRight="SightFireRight"
	SightFireAnimLeft="SightFireLeft"
	
	//Shovel Defaults
	bShovelLoadPrimary=False
	bShovelLoadSecondary=False
	bShovelLoadEmptyStart=False
	bShovelLoadEmptyLoop=False
	bShovelLoadEmptyEnd=False
	ShovelReloadStartAnimation="ReloadStart"
	ShovelReloadLoopAnimation="ReloadLoop"
	ShovelReloadEndAnimation="ReloadEnd"
	ShovelReloadEmptyStartAnimation="ReloadEmptyStart"
	ShovelReloadEmptyLoopAnimation="ReloadEmptyLoop"
	ShovelReloadEmptyEndAnimation="ReloadEmptyEnd"
	
	
	// Weapon Inertia
	bWeaponInertiaEnabled=True

	WeaponInertiaLookTime=0.080000
	WeaponInertiaMoveScale=0.012000
	WeaponInertiaMoveRollScale=0.600000

	WeaponInertiaMaxYaw=910.000000
	WeaponInertiaMaxPitch=600.000000
	WeaponInertiaMaxRoll=500.000000
	WeaponInertiaMaxMoveOffset=5.000000

	WeaponInertiaSpringStrength=60.000000
	WeaponInertiaSpringDamping=16.000000
	WeaponInertiaPivotBone="Tip"
	WeaponInertiaADSScale=0.1
	
	//BScoped Related Defaults
	bScoped=False
	ScopeMaskMaterial=Texture'KillingFloorWeapons.CommandoCross'
	ScopeFallbackMaterial=Shader'ScopeShaders.Zoomblur.LensShader'
	ScopeTextureOverlay=FinalBlend'KillingFloorWeapons.Xbow.CommandoCrossFinalBlend'
	ScopeLensMaterialID=0
	ScopePortalFOV=12.0
	ScopePortalFOVHigh=22.0
	ScopeZoomedDisplayFOV=60.0
	ScopeZoomedDisplayFOVHigh=35.0
	ScopeViewOffset=(X=0.0,Y=0.0,Z=0.0)
	ScopeViewOffsetHigh=(X=0.0,Y=0.0,Z=0.0)
	ScopeTextureSize=512
	ScopeTextureSizeHigh=1024
	
	FPBrassScale=1.100000
	bHasAtelier=True
	
	SkinRefs(0)=Texture'BWKF_Core_T.Misc.Invisible-Tex'
    SkinRefs(1)=Texture'BWKF_Core_T.Misc.Invisible-Tex'
	
	bHasCamos=True
	DefaultCamoWeight=100
	CamoClasses='BW_Core_KF.CamoDefault'
}