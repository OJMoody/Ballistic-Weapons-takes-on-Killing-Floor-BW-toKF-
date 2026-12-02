class Weapon_AH250Pistol_Main extends BallisticWeapon;

#exec OBJ LOAD FILE="BWKF_AH250_SN.uax"

var float LaserFireLockEndTime;

//=============================================================================
// LASER POINTER
//=============================================================================

var() BallisticLaserActor_FPStandard Laser;
var() Emitter LaserDot;


//=============================================================================
// AH250 ANIMATION STATE
//=============================================================================

simulated function bool IsChamberOpen()
{
    return MagAmmoRemaining <= 0;
}

simulated function UpdateAH250AnimationSet()
{
    if (IsChamberOpen())
    {
        IdleAnim = 'IdleOpen';
        IdleAimAnim = 'SightIdleOpen';
        ReloadAnim = 'ReloadOpen';
        SelectAnim = 'PulloutOpen';
        PutDownAnim = 'PutawayOpen';
        LaserToggleAnim = 'LightOnOffOpen';
		WeaponReloadResumeAnimation = 'ReloadResumeOpen';
    }
    else
    {
        IdleAnim = 'Idle';
        IdleAimAnim = 'SightIdle';
        ReloadAnim = 'Reload';
        SelectAnim = 'Pullout';
        PutDownAnim = 'Putaway';
        LaserToggleAnim = 'LightOnOff';
		WeaponReloadResumeAnimation = 'ReloadResume';
    }
}

simulated function PlayIdle()
{
    if (bLaserToggleInProgress)
        return;

    UpdateAH250AnimationSet();

    Super.PlayIdle();
}

simulated function ClientReload()
{
    if (bLaserToggleInProgress)
        return;

    UpdateAH250AnimationSet();

    Super.ClientReload();
}

simulated function bool IsActionLocked()
{
    local bool bLocked;

    bLocked = Level.TimeSeconds < LaserFireLockEndTime;

    return bLocked;
}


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
        Weapon_AH250Pistol_Attachment(ThirdPersonActor).bLaserOn = bLaserOn;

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


//=============================================================================
// BRING UP
//=============================================================================

simulated function BringUp(optional Weapon PrevWeapon)
{
    UpdateAH250AnimationSet();

    Super.BringUp(PrevWeapon);

    UpdateAH250AnimationSet();

    if (Instigator != None &&
        Laser == None &&
        PlayerController(Instigator.Controller) != None)
    {
        Laser = Spawn(
            class'BallisticLaserActor_FPStandard'
        );
    }

    if (ThirdPersonActor != None)
    {
        Weapon_AH250Pistol_Attachment(ThirdPersonActor).bLaserOn = bLaserOn;
    }
	
	if (Instigator != None && Instigator.IsLocallyControlled())
        SetBoneScale(0, 0.0, 'RedDotSight');
}


//=============================================================================
// PUT DOWN
//=============================================================================

simulated function bool PutDown()
{
    UpdateAH250AnimationSet();

    return Super.PutDown();
}


//=============================================================================
// LASER DOT
//=============================================================================

simulated function SpawnLaserDot(optional Vector Loc)
{
    if (LaserDot == None)
    {
        LaserDot = Spawn(
            class'Weapon_AH250Pistol_LaserDot',
            ,
            ,
            Loc
        );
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


//=============================================================================
// FIRST PERSON LASER
//=============================================================================

simulated function DrawLaserSight(Canvas Canvas)
{
    local Vector HitLocation;
    local Vector Start;
    local Vector End;
    local Vector HitNormal;
    local Vector Scale3D;
    local Vector Loc;

    local Coords LaserCoords;
    local Actor Other;

    if (ClientState == WS_Hidden || !bLaserOn || Instigator == None || Instigator.Controller == None || Laser == None)
        return;

    //=========================================================================
    // LASER BONE
    //=========================================================================

    LaserCoords = GetBoneCoords('LAM');

    Loc = LaserCoords.Origin;

    Start = Loc;

    //=========================================================================
    // LASER AIM
    //=========================================================================

    End = Start + Normal(LaserCoords.XAxis) * 5000;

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
    // LASER BEAM
    //=========================================================================

    Laser.SetLocation(Loc);

    HitLocation = ConvertFOVs(
        HitLocation,
        Instigator.Controller.FovAngle,
        DisplayFOV,
        400
    );

    Laser.SetRotation(
        Rotator(HitLocation - Loc)
    );

    Scale3D.X = VSize(HitLocation - Loc) / 128;
    Scale3D.Y = 1.000000;
    Scale3D.Z = 1.000000;

    Laser.SetDrawScale3D(Scale3D);

    Canvas.DrawActor(
        Laser,
        false,
        false,
        DisplayFOV
    );
}


//=============================================================================
// RENDER
//=============================================================================

simulated event RenderOverlays(Canvas Canvas)
{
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
    bHasLaser=True
	LaserBatteryClass=class'Weapon_AH250Pistol_LaserBattery'
    LaserOnSound=Sound'BWKF_AH250_SN.AH250.Eagle-LSight'
    LaserOffSound=Sound'BWKF_AH250_SN.AH250.Eagle-LSight'

    FireModeClass(0)=Class'BW_WD005_KF.Weapon_AH250Pistol_PrimaryFire'
    FireModeClass(1)=Class'BW_WD005_KF.Weapon_AH250Pistol_SecondaryFire'
    MeleeFireClass=Class'BW_WD005_KF.Weapon_AH250Pistol_MeleeFire'
    PickupClass=Class'BW_WD005_KF.Weapon_AH250Pistol_Pickup'
    AttachmentClass=Class'BW_WD005_KF.Weapon_AH250Pistol_Attachment'
	
	WeaponReloadAnim=Reload_Single9mm
    ItemName="AH250 'Hawk' Assault Pistol"
    Description="AH-250 'Hawk' Assault Pistol||Manufacturer: Enravion Combat Solutions|Primary: Magnum Rounds|Secondary: Scope||Built as a more affordable alternative to the AH-104, the AH-250 is an alternate design chambered for .44 magnum rounds instead of the usual $100 .600 HEAP ones. It is less accurate than the AH-104 and D49, but its 8 round magazine and faster reload times let it put more rounds down range than both. Its significant weight and recoil means it requires both hands to shoot and is harder to control than its revolver and hand cannon siblings, a fact that comes into play where range is a concern. An updated version known as the AH-250M2 'Hawk' is also available, complete with a compensator, match-grade internals, and a 6x precision scope to make aiming easier. Military adoption remains low due to the heavy recoil and impracticality of carrying around such a large sidearm, yet big game hunters have taken a liking to it, plus it remains a popular weapon in every outer planet action flick."

    MagCapacity=8
    bShowChargingBar=True

    Mesh=Mesh'BWKF_AH250_A.AH250_FP_Mesh'

	BobDamping=0.9

	WeaponModes(0)=(ModeName="Semi",ModeID="WM_SemiAuto",Value=1.000000)
	WeaponModes(1)=(ModeName="Burst",ModeID="WM_Burst",Value=3.000000,bUnavailable=True)
	WeaponModes(2)=(ModeName="Auto",ModeID="WM_FullAuto",bUnavailable=True)
	CurrentWeaponMode=0

    Priority=2
    InventoryGroup=2
    GroupOffset=1
    Weight=0.000000
    bModeZeroCanDryFire=True
    SellValue=100
	bPlusOne=True

    PlayerIronSightFOV=65
    ZoomTime=0.25
    FastZoomOutTime=0.2
    bHasAimingMode=True

	HudImage=Texture'BWKF_AH250_T.Icons.MedIcon_AH250_Unselected'
    SelectedHudImage=Texture'BWKF_AH250_T.Icons.MedIcon_AH250_Selected'
	TraderInfoTexture=Texture'BWKF_AH250_T.Icons.MedIcon_AH250'

    PlayerViewOffset=(Y=4.000000,Z=-1.000000)
    PlayerViewPivot=(Yaw=0)
    SelectSoundRef="BWKF_AH250_SN.Eagle-Pullout"
    PulloutSound=(Sound=Sound'BWKF_AH250_SN.Eagle-Pullout',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
    PutAwaySound=(Sound=Sound'BWKF_AH250_SN.Eagle-Putaway',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
    SightFXClass=Class'BW_WD005_KF.Weapon_AH250Pistol_SightLEDs'
    SightFXBone="Slide"
    ClipHitSound=(Sound=Sound'BWKF_AH250_SN.Eagle-ClipHit')
    ClipOutSound=(Sound=Sound'BWKF_AH250_SN.Eagle-ClipOut')
    ClipInSound=(Sound=Sound'BWKF_AH250_SN.Eagle-ClipIn')
	
	bScoped=True
	ScopeTextureOverlay=Texture'BWKF_AH250_T.Scope.AH250ScopeView'
	ScopeMaskMaterial=Texture'BWKF_AH250_T.Scope.AH250ScopeViewRender'
	ScopeFallbackMaterial=Combiner'BWKF_AH250_T.Scope.AH250Lens_cmb'
	ScopeLensMaterialID=2
	ScopePortalFOV=10.0
	ScopePortalFOVHigh=10.0
	
	FlashBoneName="Compensator"
}