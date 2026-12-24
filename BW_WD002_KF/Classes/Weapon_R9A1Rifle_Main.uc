class Weapon_R9A1Rifle_Main extends BallisticWeapon;


//=============================================================================
// FIREMODE ANIMATION
//=============================================================================

var bool bChangingFireMode;
var bool bFireModeReloading;
var bool bFireModeResumePending;

var() name ReloadEmptyAnimation;
var() name ReloadResumeEmptyAnimation;
var name R9SavedReloadResumeAnimation;
var bool bR9ResumeAnimationOverride;


//=============================================================================
// FIRE MODE SCOPE TEXTURES
//=============================================================================

var() texture FreezeScopeMask;
var() texture FreezeScopeOverlay;

var() texture HeatScopeMask;
var() texture HeatScopeOverlay;

var() texture BulletScopeMask;
var() texture BulletScopeOverlay;


//=============================================================================
// SELECTABLE SIGHT MODE
//=============================================================================

var bool bAlternativeSight;

var() vector AlternativeSightOffset;
var() rotator AlternativeSightRotation;
var() float AlternativeSightFOV;
var() float AlternativeSightInertiaScale;

var float OriginalSightInertiaScale;
var vector OriginalSightOffset;
var rotator OriginalSightRotation;
var float OriginalSightFOV;
var Material OriginalScopeTextureOverlay;
var KFScopeDetailSettings OriginalScopeDetail;


replication
{
    reliable if (Role == ROLE_Authority)
        ClientSetDefaultFireMode;
}

simulated function BringUp(optional Weapon PrevWeapon)
{
    local name ResumeAnim;

    SelectAnim = 'Pullout';

    if (bFireModeResumePending)
    {
        if (MagAmmoRemaining > 10)
            ResumeAnim = 'ChangeFireModeResume';
        else if (MagAmmoRemaining <= 0)
            ResumeAnim = ReloadResumeEmptyAnimation;
        else
            ResumeAnim = 'ReloadResume';

        bFireModeResumePending = false;

        if (HasAnim(ResumeAnim))
        {
            R9SavedReloadResumeAnimation = WeaponReloadResumeAnimation;
            WeaponReloadResumeAnimation = ResumeAnim;
            bR9ResumeAnimationOverride = true;

            bReloadResumePending = true;
            bChangingFireMode = true;

            Super.BringUp(PrevWeapon);
        }
        else
        {
            bReloadResumePending = false;
            bChangingFireMode = false;

            Super.BringUp(PrevWeapon);
        }
    }
    else
    {
        Super.BringUp(PrevWeapon);
    }

    UpdateR9FireModeVisuals();

    if (Instigator != None && Instigator.IsLocallyControlled())
        SetBoneScale(2, 0.0, 'RDS');
        SetBoneScale(3, 0.0, 'Irons');
}

simulated event PostBeginPlay()
{
    Super.PostBeginPlay();

    OriginalSightOffset = SightOffset;
    OriginalSightRotation = SightRotation;
    OriginalSightFOV = PlayerIronSightFOV;
    OriginalSightInertiaScale = WeaponInertiaADSScale;
    OriginalScopeTextureOverlay = ScopeTextureOverlay;

    // Preserve the actual scope detail selected by the player.
    OriginalScopeDetail = KFScopeDetail;

    UpdateR9FireModeVisuals();
}

simulated function AdjustIngameScope()
{
    // Keep the saved standard-scope setting synchronised
    // when the player changes scope detail in-game.
    if (!bAlternativeSight)
        OriginalScopeDetail = KFScopeDetail;

    Super.AdjustIngameScope();
}

simulated function ToggleR9Sight()
{
	if (bIsReloading || bReloadResumePlaying ||
        bBallisticAltReload || ClientState != WS_ReadyToFire)
        return;

    // Exit ADS without changing the current sight configuration.
    if (bAimingRifle)
    {
        PerformZoom(false);
        return;
    }

    if (IsHoldingMelee() || !CanZoomNow())
        return;

    // Only select the red dot when entering ADS.
    bAlternativeSight = true;

    SightOffset = AlternativeSightOffset;
	SightRotation = AlternativeSightRotation;
	PlayerIronSightFOV = AlternativeSightFOV;
	WeaponInertiaADSScale = AlternativeSightInertiaScale;

    bScoped = true;
    bHasScope = true;
	
    KFScopeDetail = KF_TextureScope;
    ScopeTextureOverlay = None;

    PerformZoom(true);
}

simulated exec function ToggleIronSights()
{
    if (!bHasAimingMode)
        return;

    if (ClientState == WS_BringUp || bReloadResumePlaying)
        return;

    if (bAimingRifle)
    {
        if (bBallisticAltReload)
            return;

        PerformZoom(false);
        return;
    }

    if (bIsReloading || bBallisticAltReload ||
        IsHoldingMelee() || !CanZoomNow())
        return;

    // Select the standard scope.
    bAlternativeSight = false;

    SightOffset = OriginalSightOffset;
	SightRotation = OriginalSightRotation;
	PlayerIronSightFOV = OriginalSightFOV;
	WeaponInertiaADSScale = OriginalSightInertiaScale;

    bScoped = true;
    bHasScope = true;

    KFScopeDetail = OriginalScopeDetail;
    UpdateR9FireModeVisuals();

    PerformZoom(true);
}


//=============================================================================
// FIREMODE VISUALS
//=============================================================================

simulated function UpdateR9FireModeVisuals()
{
    local Weapon_R9A1Rifle_Attachment R9Attachment;

    switch (CurrentWeaponMode)
    {
        case 0:
            SetBoneScale(0, 1.0, 'BulletMag');
            SetBoneScale(1, 0.0, 'LaserMag');
            ScopeMaskMaterial = FreezeScopeMask;

            if (!bAlternativeSight)
                ScopeTextureOverlay = FreezeScopeOverlay;
            break;

        case 1:
            SetBoneScale(0, 0.0, 'BulletMag');
            SetBoneScale(1, 1.0, 'LaserMag');
            ScopeMaskMaterial = HeatScopeMask;

            if (!bAlternativeSight)
                ScopeTextureOverlay = HeatScopeOverlay;
            break;

        case 2:
            SetBoneScale(0, 1.0, 'BulletMag');
            SetBoneScale(1, 0.0, 'LaserMag');
            ScopeMaskMaterial = BulletScopeMask;

            if (!bAlternativeSight)
                ScopeTextureOverlay = BulletScopeOverlay;
            break;
    }

    // Update the rendered scope's cached mask material.
    if (ScopeScriptedCombiner != None)
        ScopeScriptedCombiner.Material1 = ScopeMaskMaterial;

    // Update the third-person attachment visuals.
    R9Attachment = Weapon_R9A1Rifle_Attachment(ThirdPersonActor);

    if (R9Attachment != None)
        R9Attachment.UpdateR9Visuals();
}

simulated function Notify_ChangeFireMode()
{
    UpdateR9FireModeVisuals();
}

simulated function ClientSwitchWeaponMode(byte NewMode)
{
    local name FireModeReloadAnim;

    // Do not allow firemode changes while drawing the weapon.
    if (ClientState == WS_BringUp)
        return;

    // Do not allow another firemode change during an active animation.
    if (bChangingFireMode || bFireModeReloading || bIsReloading)
        return;

    Super.ClientSwitchWeaponMode(NewMode);

    if (bAimingRifle)
    {
        ZoomOut(true);

        if (Role < ROLE_Authority)
            ServerZoomOut(false);
    }

    if (MagAmmoRemaining > 10)
    {
        if (HasAnim('ChangeFireMode'))
        {
            bChangingFireMode = true;
            bFireModeReloading = false;

            PlayAnim('ChangeFireMode', 1.0, 0.0);
        }
    }
    else
    {
        FireModeReloadAnim = ReloadAnim;

        if (MagAmmoRemaining <= 0)
            FireModeReloadAnim = ReloadEmptyAnimation;

        if (HasAnim(FireModeReloadAnim))
        {
            bChangingFireMode = true;
            bFireModeReloading = true;
            bIsReloading = false;

            PlayAnim(FireModeReloadAnim, 1.0, 0.0);
        }
    }
}

simulated function AnimEnd(int Channel)
{
    local name AnimName;
    local float AnimFrame;
    local float AnimRate;

    GetAnimParams(Channel, AnimName, AnimFrame, AnimRate);

    if (Channel == 0)
    {
        // Empty-magazine or normal firemode reload completed.
        if (bFireModeReloading &&
            (AnimName == ReloadAnim || AnimName == ReloadEmptyAnimation))
        {
            bChangingFireMode = false;
            bFireModeReloading = false;

            bBallisticClipOut = false;
            bBallisticReloadClipIn = false;
            bBallisticReload = false;
            bReloadResumePending = false;
            BallisticReloadStage = 0;
        }
    }

    // Let BallisticWeapon handle resume completion while the
    // temporary WeaponReloadResumeAnimation is still active.
    Super.AnimEnd(Channel);
	
	//=============================================================================
	// EMPTY RELOAD COMPLETION
	//=============================================================================

	if (Channel == 0 && bIsReloading && AnimName == ReloadEmptyAnimation)
	{
		if (Role < ROLE_Authority)
			ServerReloadAnimationFinished();

		bIsReloading = false;
		bReloadEffectDone = false;
		bReloadResumePending = false;
		bBallisticReloadClipIn = false;
		BallisticReloadStage = 0;
	}

    if (Channel == 0)
    {
        // Restore the original resume animation only after
        // the parent class has processed the completed animation.
        if (bR9ResumeAnimationOverride &&
            AnimName == WeaponReloadResumeAnimation)
        {
            WeaponReloadResumeAnimation = R9SavedReloadResumeAnimation;
            bR9ResumeAnimationOverride = false;

            bChangingFireMode = false;
            bFireModeReloading = false;
            bFireModeResumePending = false;
        }

        // Normal firemode animation completed.
        if (bChangingFireMode && AnimName == 'ChangeFireMode')
        {
            bChangingFireMode = false;
            PlayIdle();
            return;
        }
    }
}

simulated function ZoomIn(bool bClient)
{
    if (bChangingFireMode)
        return;

    Super.ZoomIn(bClient);
}

simulated exec function SwitchWeaponMode(optional byte ModeNum)
{
    // Prevent firemode changes while the weapon is being drawn.
    if (ClientState == WS_BringUp)
        return;

    if (bChangingFireMode)
        return;

    if (bIsReloading)
        return;

    if (MeleeState == MS_Held ||
        MeleeState == MS_Pending ||
        MeleeState == MS_Strike ||
        MeleeState == MS_StrikePending)
        return;

    Super.SwitchWeaponMode(ModeNum);
}

simulated function MeleeHoldImpl()
{
    if (bChangingFireMode)
        return;

    Super.MeleeHoldImpl();
}

simulated function bool PutDown()
{
    if (bChangingFireMode)
    {
        bFireModeResumePending = true;
        bReloadResumePending = false;

        bIsReloading = false;
        bFireModeReloading = false;
    }

    return Super.PutDown();
}

simulated function Notify_NoClipIn()
{
    local name AnimName;
    local float AnimFrame, AnimRate;

    GetAnimParams(0, AnimName, AnimFrame, AnimRate);

    if (bReloadResumePlaying && AnimName == 'ChangeFireModeResume')
    {
        bReloadResumePlaying = false;
        bChangingFireMode = false;
        bFireModeReloading = false;
        bBallisticClipOut = false;
        bBallisticReloadClipIn = false;
        bBallisticReload = false;
        bReloadResumePending = false;
        BallisticReloadStage = 0;

        class'BUtil'.static.PlayFullSound(self, ClipInSound, true);
        return;
    }

    bBallisticClipOut = false;
    bReloadResumePending = false;
    bBallisticReloadClipIn = false;
    bBallisticReload = false;
    BallisticReloadStage = 0;

    class'BUtil'.static.PlayFullSound(self, ClipInSound, true);
}


//=============================================================================
// STANDARD RELOAD ANIMATION
//=============================================================================

simulated function ClientReload()
{
    local float ReloadMulti;
    local name ReloadToPlay;

    if (bHasAimingMode && bAimingRifle)
    {
        FireMode[1].bIsFiring = false;

        ZoomOut(false);

        if (Role < ROLE_Authority)
            ServerZoomOut(false);
    }

    if (KFPlayerReplicationInfo(Instigator.PlayerReplicationInfo) != None &&
        KFPlayerReplicationInfo(Instigator.PlayerReplicationInfo).ClientVeteranSkill != None)
    {
        ReloadMulti = KFPlayerReplicationInfo(Instigator.PlayerReplicationInfo).ClientVeteranSkill.Static.GetReloadSpeedModifier(
            KFPlayerReplicationInfo(Instigator.PlayerReplicationInfo), self);
    }
    else
    {
        ReloadMulti = 1.0;
    }

    bIsReloading = true;

    if (MagAmmoRemaining <= 0 && HasAnim(ReloadEmptyAnimation))
        ReloadToPlay = ReloadEmptyAnimation;
    else
        ReloadToPlay = ReloadAnim;

    PlayAnim(ReloadToPlay, ReloadAnimRate * ReloadMulti, 0.1);
}


function int ManageHeatInteraction(Pawn P, int HeatPerShot)
{
    local Weapon_R9A1Rifle_HeatManager HM;
    local int HeatBonus;

    if (P == None)
        return 0;

    foreach P.BasedActors(class'Weapon_R9A1Rifle_HeatManager', HM)
        break;

    if (HM == None)
    {
        HM = Spawn(
            class'Weapon_R9A1Rifle_HeatManager',
            P,
            ,
            P.Location + vect(0,0,-30)
        );

        if (HM != None)
            HM.SetBase(P);
    }

    if (HM != None)
    {
        HeatBonus = HM.Heat;

        if (Vehicle(P) != None)
            HM.AddHeat(HeatPerShot / 4);
        else
            HM.AddHeat(HeatPerShot);
    }

    return HeatBonus;
}

simulated function ClientSetDefaultFireMode(byte NewMode)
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
    UpdateR9FireModeVisuals();
}

function SetDefaultFireMode()
{
    local KFPlayerReplicationInfo KFPRI;
    local byte NewMode;

    if (Instigator == None)
        return;

    KFPRI = KFPlayerReplicationInfo(Instigator.PlayerReplicationInfo);

    if (KFPRI == None)
        return;

    if (KFPRI.ClientVeteranSkill == class'KFVetFirebug')
        NewMode = 1;
    else if (KFPRI.ClientVeteranSkill == class'KFVetFieldMedic')
        NewMode = 0;
    else
        NewMode = 2;

    CurrentWeaponMode = NewMode;

    if (FireMode[0] != None)
    {
        if (BallisticInstantFire(FireMode[0]) != None)
            BallisticInstantFire(FireMode[0]).SwitchWeaponMode(CurrentWeaponMode);
        else if (BallisticShotgunFire(FireMode[0]) != None)
            BallisticShotgunFire(FireMode[0]).SwitchWeaponMode(CurrentWeaponMode);
    }

    CheckBurstMode();

    if (Role == ROLE_Authority)
        ClientSetDefaultFireMode(CurrentWeaponMode);
}

function GiveTo(Pawn Other, optional Pickup Pickup)
{
    local Weapon_R9A1Rifle_Pickup R9Pickup;

    Super.GiveTo(Other, Pickup);

    if (Role != ROLE_Authority)
        return;

    R9Pickup = Weapon_R9A1Rifle_Pickup(Pickup);

    // Restore the saved mode when picking up a dropped R9A1.
    if (R9Pickup != None &&
        Pickup.bDropped &&
        R9Pickup.bHasSavedWeaponMode)
    {
        CurrentWeaponMode = R9Pickup.SavedWeaponMode;

        if (FireMode[0] != None)
        {
            if (BallisticInstantFire(FireMode[0]) != None)
                BallisticInstantFire(FireMode[0]).SwitchWeaponMode(CurrentWeaponMode);
            else if (BallisticShotgunFire(FireMode[0]) != None)
                BallisticShotgunFire(FireMode[0]).SwitchWeaponMode(CurrentWeaponMode);
        }

        CheckBurstMode();

        ClientSetDefaultFireMode(CurrentWeaponMode);
    }
    else
    {
        SetDefaultFireMode();
    }

    UpdateR9FireModeVisuals();
}


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    bAlternativeSight=False
	AlternativeSightOffset=(X=5.000000,Y=15.900000,Z=8.900000)
	AlternativeSightRotation=(Pitch=0,Yaw=0,Roll=2048)
	AlternativeSightFOV=80.000000
	AlternativeSightInertiaScale=0.01
	
	ReloadEmptyAnimation="ReloadEmpty"
	ReloadResumeEmptyAnimation="ReloadResumeEmpty"
	
	FireModeClass(0)=Class'BW_WD002_KF.Weapon_R9A1Rifle_PrimaryFire'
    FireModeClass(1)=Class'BW_WD002_KF.Weapon_R9A1Rifle_SecondaryFire'
    MeleeFireClass=Class'BW_WD002_KF.Weapon_R9A1Rifle_MeleeFire'
    PickupClass=Class'BW_WD002_KF.Weapon_R9A1Rifle_Pickup'
    AttachmentClass=Class'BW_WD002_KF.Weapon_R9A1Rifle_Attachment'
	
	SelectSoundRef="BWKF_WD002_R9A1_SN.R9A1.USSR-Pullout"
    PulloutSound=(Sound=Sound'BWKF_WD002_R9A1_SN.R9A1.USSR-Pullout',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
    PutAwaySound=(Sound=Sound'BWKF_WD002_R9A1_SN.R9A1.USSR-Putaway',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
	CockSound=(Sound=Sound'BWKF_WD002_R9A1_SN.R9A1.USSR-Cock')
    ClipOutSound=(Sound=Sound'BWKF_WD002_R9A1_SN.R9A1.USSR-ClipOut')
    ClipInSound=(Sound=Sound'BWKF_WD002_R9A1_SN.R9A1.USSR-ClipHit')
    ClipHitSound=(Sound=Sound'BWKF_WD002_R9A1_SN.R9A1.USSR-ClipIn')
	
	WeaponReloadAnim=Reload_M14
    ItemName="R9A1 Rangers Rifle"
    Description="Outstanding reliability and durability in the field are what characterise one of Black & Wood's legendary rifles. Though not widely used by most military forces, the R9 is renowned for its near indestructable design, and superb reliability. Those who use the weapon, mostly snipers, hunters, and specialised squads, swear by it's accuracy and dependability. Often used without fancy features or burdening devices such as optical scopes and similar attachements, the R9 is a true legend with it's users."
	
    MagCapacity=10

    Mesh=Mesh'BWKF_WD002_R9A1_A.R9A1_FP_Mesh'

	WeaponModes(0)=(ModeName="Freeze Rounds",ModeID="WM_FreezeRounds",Value=1.000000)
	WeaponModes(1)=(ModeName="Heat Ray",ModeID="WM_HeatRay",Value=1.000000)
	WeaponModes(2)=(ModeName="Bullets",ModeID="WM_Bullets",Value=1.000000)
	CurrentWeaponMode=2

    Priority=6
    InventoryGroup=3
    GroupOffset=9
    Weight=6.000000
    bModeZeroCanDryFire=True
    SellValue=400
	bPlusOne=True

    PlayerIronSightFOV=35
    ZoomTime=0.45
    FastZoomOutTime=0.3
    bHasAimingMode=True

	HudImage=Texture'BWKF_WD002_R9A1_T.Icons.MedIcon_R9A1_Unselected'
    SelectedHudImage=Texture'BWKF_WD002_R9A1_T.Icons.MedIcon_R9A1_Selected'
	TraderInfoTexture=Texture'BWKF_WD002_R9A1_T.Icons.MedIcon_R9A1'
	
	WeaponInertiaADSScale=0.1

    PlayerViewOffset=(X=60.000000,Y=30.000000,Z=-10.000000)
    SightFXClass=Class'BW_WD002_KF.Weapon_R9A1Rifle_SightLEDs'
    SightFXBone="tip"
	
	bScoped=True
	ScopeTextureOverlay=Texture'BWKF_WD002_R9A1_T.Scope.R9A1ScopeView'
	ScopeMaskMaterial=Texture'BWKF_WD002_R9A1_T.Scope.R9A1ScopeViewRender'
	ScopeFallbackMaterial=Combiner'BWKF_WD002_R9A1_T.Scope.R9A1Lens_cmb'
	ScopeLensMaterialID=2
	ScopePortalFOV=15.0
	ScopePortalFOVHigh=15.0
	
	FreezeScopeMask=Texture'BWKF_WD002_R9A1_T.Scope.R9A1ScopeViewRenderBlue'
	FreezeScopeOverlay=Texture'BWKF_WD002_R9A1_T.Scope.R9A1ScopeViewBlue'

	HeatScopeMask=Texture'BWKF_WD002_R9A1_T.Scope.R9A1ScopeViewRenderRed'
	HeatScopeOverlay=Texture'BWKF_WD002_R9A1_T.Scope.R9A1ScopeViewRed'

	BulletScopeMask=Texture'BWKF_WD002_R9A1_T.Scope.R9A1ScopeViewRender'
	BulletScopeOverlay=Texture'BWKF_WD002_R9A1_T.Scope.R9A1ScopeView'
}