class Weapon_MOD7Rifle_Main extends BallisticWeapon;

var name SelectedEmptyReloadEndAnimation;
var float LaserFireLockEndTime;

//=============================================================================
// LASER POINTER
//=============================================================================

var() BallisticLaserActor_FPStandard Laser;
var() Emitter LaserDot;


//=============================================================================
// SERVER LASER TOGGLE
//=============================================================================

function ServerStartLaserToggle()
{
    if (!bHasLaser)
        return;

    if (bIsReloading)
        return;

    if (Instigator != None && Instigator.IsLocallyControlled())
        StartLaserToggleAnimation();
}

simulated function RequestLaserToggle()
{
    if (!bHasLaser)
        return;

    if (bIsReloading)
        return;

    if (bLaserToggleInProgress)
        return;

    if (KFHumanPawn(Instigator) != None)
    {
        if (KFHumanPawn(Instigator).TorchBatteryLife <= 0)
            return;
    }

    LaserFireLockEndTime = Level.TimeSeconds + 0.65;

    UpdateMOD7AnimationSet();
    StartLaserToggleAnimation();
}


//=============================================================================
// CLIENT ANIMATION
//=============================================================================

simulated function MeleeHoldImpl()
{
    if (bLaserToggleInProgress)
        return;

    Super.MeleeHoldImpl();
}

simulated function AnimEnd(int Channel)
{
    local name AnimName;
    local float Frame;
    local float Rate;

    if (Channel == 0)
    {
        GetAnimParams(0, AnimName, Frame, Rate);
    }

    if (Channel == 0 && bLaserToggleInProgress)
    {
        if (AnimName == LaserToggleActiveAnim)
        {
            bLaserToggleInProgress = false;
            LaserToggleActiveAnim = '';
        }
    }

    Super.AnimEnd(Channel);
}


//=============================================================================
// CLIENT LASER SWITCH
//=============================================================================

simulated function ClientSwitchLaser()
{
    if (ThirdPersonActor != None)
        Weapon_MOD7Rifle_Attachment(ThirdPersonActor).bLaserOn = bLaserOn;

    if (bLaserOn)
        SpawnLaserDot();
    else
        KillLaserDot();
}

simulated function bool HandleFlashlightToggle()
{
    LightFire();
    return true;
}

simulated function LightFire()
{
    RequestLaserToggle();
}

simulated function ClientReload()
{
    if (bLaserToggleInProgress)
        return;

    Super.ClientReload();
}

simulated function bool IsActionLocked()
{
    local bool bLocked;

    bLocked = Level.TimeSeconds < LaserFireLockEndTime;

    return bLocked;
}


//=============================================================================
// LASER DOT
//=============================================================================

simulated function SpawnLaserDot(optional Vector Loc)
{
    if (LaserDot == None)
    {
        LaserDot = Spawn(class'Weapon_MOD7Rifle_LaserDot',,,Loc);
    }
}


simulated function KillLaserDot()
{
    if (LaserDot != None)
    {
        LaserDot.Kill();
        LaserDot = None;
    }
}

simulated function UpdateMOD7AnimationSet()
{
    if (MagAmmoRemaining <= 0)
        LaserToggleAnim = 'LightOnOffEmpty';
    else
        LaserToggleAnim = 'LightOnOff';
}

simulated function BringUp(optional Weapon PrevWeapon)
{
    UpdateMOD7AnimationSet();

    if (MagAmmoRemaining <= 0)
        SelectAnim = 'PulloutEmpty';
    else
        SelectAnim = default.SelectAnim;

    Super.BringUp(PrevWeapon);

    UpdateMOD7AnimationSet();
	
	if (Instigator != None && Laser == None && PlayerController(Instigator.Controller) != None)
    {
        Laser = Spawn(class'BallisticLaserActor_FPStandard');
    }
	
	if (ThirdPersonActor != None)
    {
        Weapon_MOD7Rifle_Attachment(ThirdPersonActor).bLaserOn = bLaserOn;
    }
}

simulated function bool PutDown()
{
    if (MagAmmoRemaining <= 0)
        PutDownAnim = 'PutawayEmpty';
    else
        PutDownAnim = default.PutDownAnim;

    return Super.PutDown();
}

simulated function PlayIdle()
{
    if (bLaserToggleInProgress)
        return;
	
	// Preserve normal melee preparation.
    if (MeleeState == MS_Pending)
    {
        Super.PlayIdle();
        return;
    }

    if (MagAmmoRemaining <= 0)
    {
        if (bAimingRifle)
        {
            if (HasAnim('SightIdleEmpty'))
            {
                PlayAnim('SightIdleEmpty', 1.0);
                FreezeAnimAt(0.0);
            }
            else
                Super.PlayIdle();
        }
        else if (HasAnim('IdleEmpty'))
			LoopAnim('IdleEmpty', 1.0);
        else
            Super.PlayIdle();
    }
    else
        Super.PlayIdle();
}

function BeginBallisticShovelReload()
{
    SelectedEmptyReloadEndAnimation = '';
    Super.BeginBallisticShovelReload();
}

simulated function name GetShovelReloadEndAnimation()
{
    if (bShovelReloadEmpty && bShovelLoadEmptyEnd)
    {
        if (SelectedEmptyReloadEndAnimation == '')
        {
            if (FRand() < 0.99)
                SelectedEmptyReloadEndAnimation = 'ReloadEndEmpty';
            else
                SelectedEmptyReloadEndAnimation = 'ReloadEndEmptySpecial';
        }

        if (HasAnim(SelectedEmptyReloadEndAnimation))
            return SelectedEmptyReloadEndAnimation;
    }

    return Super.GetShovelReloadEndAnimation();
}

simulated function ClientPlayShovelReloadAnimation(name AnimName, bool bEmptyStart, int NormalCapacity, byte ReloadMode)
{
    if (AnimName == 'ReloadEndEmptyNormal' || AnimName == 'ReloadEndEmpty')
        SelectedEmptyReloadEndAnimation = AnimName;

    Super.ClientPlayShovelReloadAnimation(AnimName, bEmptyStart, NormalCapacity, ReloadMode);
}


//=============================================================================
// FOV CONVERSION
//=============================================================================

simulated function Vector ConvertFOVs(
    Vector InVec,
    float InFOV,
    float OutFOV,
    float Distance
)
{
    local Vector ViewLoc;
    local Vector OutVec;
    local Vector Dir;
    local Vector X;
    local Vector Y;
    local Vector Z;

    local Rotator ViewRot;

    ViewLoc = Instigator.Location + Instigator.EyePosition();

    ViewRot = Instigator.GetViewRotation();

    Dir = InVec - ViewLoc;

    GetAxes(
        ViewRot,
        X,
        Y,
        Z
    );

    OutVec.X =
        Distance /
        Tan(OutFOV * PI / 360);

    OutVec.Y =
        (Dir dot Y) *
        (Distance / Tan(InFOV * PI / 360)) /
        (Dir dot X);

    OutVec.Z =
        (Dir dot Z) *
        (Distance / Tan(InFOV * PI / 360)) /
        (Dir dot X);

    OutVec = OutVec >> ViewRot;

    return OutVec + ViewLoc;
}


simulated function DrawLaserSight(Canvas Canvas)
{
    local Vector HitLocation;
    local Vector Start;
    local Vector End;
    local Vector HitNormal;
    local Vector Scale3D;
    local Vector Loc;
    local Vector LaserDirection;
    local Vector ScopeDrawOffset;
    local Vector SightWorldOffset;
    local Vector LaserDrawOffset;
    local Vector CameraLocation;
    local Vector SavedWeaponLocation;
    local Vector ScopedWeaponLocation;
    local Vector ZoomedOffset;

    local Coords LaserCoords;
    local Actor Other;

    local PlayerController PC;
    local Rotator CameraRotation;
    local Rotator LaserDrawRotation;
    local Rotator SavedWeaponRotation;

    local bool bModelScopeADS;

    if (ClientState == WS_Hidden || !bLaserOn || Instigator == None ||
        Instigator.Controller == None || Laser == None)
        return;

    PC = PlayerController(Instigator.Controller);

    //=========================================================================
    // DETERMINE RENDERING MODE
    //=========================================================================

    bModelScopeADS =
        bScoped &&
        bAimingRifle &&
        (KFScopeDetail == KF_ModelScope || KFScopeDetail == KF_ModelScopeHigh) &&
        ScopeScriptedTexture != None &&
        ScopeScriptedShader != None &&
        !bBWThirdPersonCamera &&
        PC != None;

    //=========================================================================
    // GET HIP-FIRE TIP2 POSITION
    //=========================================================================

    LaserCoords = GetBoneCoords('tip2');

    Loc = LaserCoords.Origin;
    LaserDirection = LaserCoords.XAxis;

    //=========================================================================
    // RECONSTRUCT SCOPED WEAPON TRANSFORM
    //=========================================================================

    if (bModelScopeADS)
    {
        ZoomedOffset = Instigator.CalcZoomedDrawOffset(self);

        if (KFScopeDetail == KF_ModelScopeHigh)
            ScopeDrawOffset = ZoomedOffset + ScopeViewOffsetHigh;
        else
            ScopeDrawOffset = ZoomedOffset + ScopeViewOffset;

        SightWorldOffset =
            (SightOffset * SightOffsetAlpha) >> Instigator.GetViewRotation();

        ScopeDrawOffset += SightWorldOffset;

        CameraRotation = PC.Rotation;

        Canvas.GetCameraLocation(CameraLocation, CameraRotation);

        // Save normal weapon transform.
        SavedWeaponLocation = Location;
        SavedWeaponRotation = Rotation;

        // Reconstruct scoped weapon transform.
        ScopedWeaponLocation =
            CameraLocation + (ScopeDrawOffset >> PC.Rotation);

        SetLocation(ScopedWeaponLocation);
        SetRotation(PC.Rotation + WeaponInertiaRotation);

        // Obtain tip2 under reconstructed scoped transform.
        LaserCoords = GetBoneCoords('tip2');

        Loc = LaserCoords.Origin;
        LaserDirection = LaserCoords.XAxis;

        // Convert tip2 into DrawBoundActor offset space.
        // The inverted bone offset is confirmed by the debug-marker test.
        LaserDrawOffset =
            ScopeDrawOffset -
            ((LaserCoords.Origin - Location) << Rotation);

        // Restore normal weapon transform.
        SetLocation(SavedWeaponLocation);
        SetRotation(SavedWeaponRotation);
    }

    //=========================================================================
    // LASER AIM
    //=========================================================================

    Start = Loc;
    End = Start + Normal(LaserDirection) * 5000;

    //=========================================================================
    // TRACE
    //=========================================================================

    Other = FireMode[0].Trace(
        HitLocation,
        HitNormal,
        End,
        Start,
        true
    );

    if (Other == None)
        HitLocation = End;

    //=========================================================================
    // LASER DOT
    //=========================================================================

    if (LaserDot == None)
        SpawnLaserDot(HitLocation);

    if (LaserDot != None)
    {
        LaserDot.SetLocation(HitLocation);

        Canvas.DrawActor(
            LaserDot,
            false,
            false,
            Instigator.Controller.FovAngle
        );
    }

    //=========================================================================
    // LASER BEAM FOV CONVERSION
    //=========================================================================

    HitLocation = ConvertFOVs(
        HitLocation,
        Instigator.Controller.FovAngle,
        DisplayFOV,
        400
    );

    Scale3D.X = VSize(HitLocation - Loc) / 128;
    Scale3D.Y = 1.0;
    Scale3D.Z = 1.0;

    Laser.SetDrawScale3D(Scale3D);

    //=========================================================================
    // HIP-FIRE RENDERING
    //=========================================================================

    if (!bModelScopeADS)
    {
        Laser.SetLocation(Loc);
        Laser.SetRotation(Rotator(HitLocation - Loc));

        Laser.bHidden = false;

        Canvas.DrawActor(
            Laser,
            false,
            false,
            DisplayFOV
        );

        Laser.bHidden = true;
    }

    //=========================================================================
    // MODEL-SCOPE ADS RENDERING
    //=========================================================================

    else
    {
        LaserDrawRotation = Rotator(HitLocation - Loc) - PC.Rotation;

        Laser.bHidden = false;

        Canvas.DrawBoundActor(
            Laser,
            false,
            false,
            DisplayFOV,
            PC.Rotation,
            LaserDrawRotation,
            LaserDrawOffset
        );

        Laser.bHidden = true;
    }
}


//=============================================================================
// RENDER
//=============================================================================

simulated event RenderOverlays(Canvas Canvas)
{
    if (Laser != None)
        Laser.bHidden = true;

    Super.RenderOverlays(Canvas);

    if (!IsInState('Lowered') && !bBWThirdPersonCamera)
        DrawLaserSight(Canvas);
}


//=============================================================================
// CLEANUP
//=============================================================================

simulated function Destroyed()
{
    default.bLaserOn = false;

    if (Laser != None)
        Laser.Destroy();

    if (LaserDot != None)
        LaserDot.Destroy();

    Super.Destroyed();
}


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
	bShowChargingBar=True
	bHasLaser=True
	LaserBatteryClass=class'Weapon_MOD7Rifle_LaserBattery'
    LaserOnSound=Sound'BWKF_WD007_MOD7_SN.Marlin.Marlin-LSight'
    LaserOffSound=Sound'BWKF_WD007_MOD7_SN.Marlin.Marlin-LSight'
	
	FireModeClass(0)=Class'BW_WD007_KF.Weapon_MOD7Rifle_PrimaryFire'
    FireModeClass(1)=Class'BW_WD007_KF.Weapon_MOD7Rifle_SecondaryFire'
    MeleeFireClass=Class'BW_WD007_KF.Weapon_MOD7Rifle_MeleeFire'
    PickupClass=Class'BW_WD007_KF.Weapon_MOD7Rifle_Pickup'
    AttachmentClass=Class'BW_WD007_KF.Weapon_MOD7Rifle_Attachment'

	SelectSoundRef="BWKF_WD002_Marlin_SN.Marlin.Mar-Pullout"
    PulloutSound=(Sound=Sound'BWKF_WD002_Marlin_SN.Marlin.Mar-Pullout',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
    PutAwaySound=(Sound=Sound'BWKF_WD002_Marlin_SN.Marlin.Mar-Putaway',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
	CockSound=(Sound=Sound'BWKF_WD002_Marlin_SN.Marlin.Mar-Cock')
    ClipInSound=(Sound=SoundGroup'BWKF_WD002_Marlin_SN.Marlin.Mar-Shell')
	
	WeaponReloadAnim=Reload_Winchester
    ItemName="Redwood Mod-7X Evolution"
	Description="Redwood Firearms' Mod-7X Evolution represents a significant advancement in their precision rifle engineering, combining the reliability of traditional hunting rifles with modern tactical versatility. Designed for exceptional accuracy and adaptability, the Mod-7X features an advanced modular platform capable of accommodating a variety of attachments and configurations. Its refined operating system and precision-engineered barrel deliver outstanding performance at extended ranges, making it equally suited to professional applications and demanding sporting use. A highly capable rifle, the Mod-7X Evolution demonstrates Redwood's commitment to pushing the boundaries of modern firearms design."
	
    MagCapacity=8

    Mesh=Mesh'BWKF_WD007_MOD7_A.MOD7X_FP_Mesh'
	DrawScale=2.000000

	WeaponModes(0)=(ModeName="Lever Action",ModeID="WM_SemiAuto",Value=1.000000)
	WeaponModes(1)=(ModeName="Burst",ModeID="WM_Burst",Value=3.000000)
	WeaponModes(2)=(ModeName="Auto",ModeID="WM_FullAuto",bUnavailable=True)
	CurrentWeaponMode=0

    Priority=6
    InventoryGroup=3
    GroupOffset=34
    Weight=6.000000
    bModeZeroCanDryFire=True
    SellValue=300
	bPlusOne=True
	bShowAmmoAsRounds=True
	
	bShovelLoadPrimary=True
	bShovelLoadEmptyStart=True
	bShovelLoadEmptyLoop=True
	bShovelLoadEmptyEnd=True
	ShovelReloadStartAnimation=ReloadStart
    ShovelReloadLoopAnimation=ReloadLoop
    ShovelReloadEndAnimation=ReloadEnd
	ShovelReloadEmptyStartAnimation=ReloadStartEmpty
	ShovelReloadEmptyLoopAnimation=ReloadLoopEmpty
	ShovelReloadEmptyEndAnimation=ReloadEndEmptyNormal

    PlayerIronSightFOV=35
    ZoomTime=0.4
    FastZoomOutTime=0.2
    bHasAimingMode=True

	HudImage=Texture'BWKF_WD007_MOD7_T.Icons.MedIcon_MOD7_Unselected'
    SelectedHudImage=Texture'BWKF_WD007_MOD7_T.Icons.MedIcon_MOD7_Selected'
	TraderInfoTexture=Texture'BWKF_WD007_MOD7_T.Icons.MedIcon_MOD7'

    PlayerViewOffset=(X=20.000000,Y=10.000000,Z=-7.000000)
    SightFXClass=Class'BW_WD007_KF.Weapon_MOD7Rifle_SightLEDS'
    SightFXBone="tip"
	
	bScoped=True
	ScopeTextureOverlay=Texture'BWKF_WD007_MOD7_T.Scope.MOD7ScopeView'
	ScopeMaskMaterial=Texture'BWKF_WD007_MOD7_T.Scope.MOD7ScopeViewRender'
	ScopeFallbackMaterial=Combiner'BWKF_WD007_MOD7_T.Scope.MOD7Lens_cmb'
	ScopeLensMaterialID=2
	ScopePortalFOV=8.0
	ScopePortalFOVHigh=8.0
}