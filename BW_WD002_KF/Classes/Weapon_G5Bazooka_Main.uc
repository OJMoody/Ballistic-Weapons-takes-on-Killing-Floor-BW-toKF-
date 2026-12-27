class Weapon_G5Bazooka_Main extends BallisticWeapon;

var() BUtil.FullSound	HatchSound;
var() BUtil.FullSound EmptyLoopLoadSound;
var bool bG5LaserWasOn;
var Weapon_G5Bazooka_LaserActor Laser;
var Weapon_G5Bazooka_LaserDot LaserDot;

var bool bG5EmptyReloadLoopPlayed;

simulated function ClientSwitchLaser()
{
    if (ThirdPersonActor != None)
        Weapon_G5Bazooka_Attachment(ThirdPersonActor).bLaserOn = bLaserOn;

    if (bLaserOn)
        SpawnLaserDot();
    else
        KillLaserDot();
}

simulated function SpawnLaserDot(optional Vector Loc)
{
    if (LaserDot == None)
    {
        LaserDot = Spawn(
            class'Weapon_G5Bazooka_LaserDot',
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

simulated function BringUp(optional Weapon PrevWeapon)
{
    Super.BringUp(PrevWeapon);

    if (Instigator != None &&
        Laser == None &&
        PlayerController(Instigator.Controller) != None)
    {
        Laser = Spawn(class'Weapon_G5Bazooka_LaserActor');
    }

    if (ThirdPersonActor != None)
        Weapon_G5Bazooka_Attachment(ThirdPersonActor).bLaserOn = bLaserOn;

    ClientSwitchLaser();
}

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

    GetAxes(ViewRot, X, Y, Z);

    OutVec.X = Distance / Tan(OutFOV * PI / 360);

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

    local Coords LaserCoords;
    local Actor Other;

    if (ClientState == WS_Hidden ||
        !bLaserOn ||
        Instigator == None ||
        Instigator.Controller == None ||
        Laser == None)
        return;

    // Laser origin on the G5 first-person mesh.
    LaserCoords = GetBoneCoords('Laser');

    Loc = LaserCoords.Origin;
    Start = Loc;

    End = Start + Normal(LaserCoords.XAxis) * 5000;

    Other = FireMode[0].Trace(
        HitLocation,
        HitNormal,
        End,
        Start,
        true
    );

    if (Other == None)
        HitLocation = End;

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

    Laser.SetLocation(Loc);

    HitLocation = ConvertFOVs(
        HitLocation,
        Instigator.Controller.FovAngle,
        DisplayFOV,
        400
    );

    Laser.SetRotation(Rotator(HitLocation - Loc));

    Scale3D.X = VSize(HitLocation - Loc) / 128;
    Scale3D.Y = 1.0;
    Scale3D.Z = 1.0;

    Laser.SetDrawScale3D(Scale3D);

    Canvas.DrawActor(
        Laser,
        false,
        false,
        DisplayFOV
    );
}

simulated event RenderOverlays(Canvas Canvas)
{
    Super.RenderOverlays(Canvas);

    if (!IsInState('Lowered') && !bBWThirdPersonCamera)
        DrawLaserSight(Canvas);
}



simulated function Notify_G5HatchOpen()
{
	if (Level.NetMode == NM_DedicatedServer)
		return;
	class'BUtil'.static.PlayFullSound(self, HatchSound);
	Weapon_G5Bazooka_PrimaryFire(FireMode[0]).FlashHatchSmoke();
}

simulated function Notify_G5HideRocket()
{
    if (Level.NetMode == NM_DedicatedServer)
        return;

    SetBoneScale(0, 0.0, 'Rocket');
}

simulated function PlayShovelReloadStartAnimation()
{
    bG5EmptyReloadLoopPlayed = false;

    if (Level.NetMode != NM_DedicatedServer)
        SetBoneScale(0, 1.0, 'Rocket');

    Super.PlayShovelReloadStartAnimation();
}

simulated function name GetShovelReloadLoopAnimation()
{
    if (bShovelReloadEmptyStart && ShovelReloadMode == 0 &&
        bG5EmptyReloadLoopPlayed &&
        ShovelReloadLoopAnimation != '' &&
        HasAnim(ShovelReloadLoopAnimation))
        return ShovelReloadLoopAnimation;

    return Super.GetShovelReloadLoopAnimation();
}

simulated function PlayShovelReloadLoopAnimation()
{
    local name AnimName;

    AnimName = GetShovelReloadLoopAnimation();

    Super.PlayShovelReloadLoopAnimation();

    if (bShovelReloadEmptyStart && ShovelReloadMode == 0 &&
        AnimName == ShovelReloadEmptyLoopAnimation)
        bG5EmptyReloadLoopPlayed = true;
}

simulated function ClientPlayShovelReloadAnimation(name AnimName, bool bEmptyStart, int NormalCapacity, byte ReloadMode)
{
    Super.ClientPlayShovelReloadAnimation(AnimName, bEmptyStart, NormalCapacity, ReloadMode);

    if (AnimName == ShovelReloadStartAnimation ||
        AnimName == ShovelReloadEmptyStartAnimation)
        bG5EmptyReloadLoopPlayed = false;
    else if (AnimName == ShovelReloadEmptyLoopAnimation)
        bG5EmptyReloadLoopPlayed = true;
}

simulated function AnimEnd(int Channel)
{
    local name AnimName;
    local float Frame;
    local float Rate;
    local int ShovelReloadTargetCapacity;

    if (Channel == 0 && bShovelReload && bG5EmptyReloadLoopPlayed)
    {
        GetAnimParams(0, AnimName, Frame, Rate);

        if (AnimName == ShovelReloadEmptyLoopAnimation)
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
                PlayShovelReloadLoopAnimation();

            return;
        }
    }

    Super.AnimEnd(Channel);
}

simulated function Notify_ShellInSmall()
{
    local name AnimName;
    local float Frame;
    local float Rate;

    GetAnimParams(0, AnimName, Frame, Rate);

    if (AnimName == ShovelReloadEmptyLoopAnimation)
        class'BUtil'.static.PlayFullSound(self, EmptyLoopLoadSound, true);
    else
        class'BUtil'.static.PlayFullSound(self, ClipInSound, true);

    HandleShovelShellIn(1);
}

simulated function RequestLaserToggle()
{
    if (bAimingRifle)
        return;

    Super.RequestLaserToggle();
}

simulated function ZoomIn(bool bAnimateTransition)
{
    local bool bWasAiming;

    bWasAiming = bAimingRifle;

    Super.ZoomIn(bAnimateTransition);

    if (!bWasAiming && bAimingRifle)
    {
        bG5LaserWasOn = bLaserOn;

        if (bG5LaserWasOn)
            ServerSetLaserOff();
    }
}

simulated function ZoomOut(bool bAnimateTransition)
{
    local bool bRestoreLaser;

    bRestoreLaser = bG5LaserWasOn;
    bG5LaserWasOn = false;

    Super.ZoomOut(bAnimateTransition);

    if (bRestoreLaser)
        ServerToggleLaser();
}

simulated function Destroyed()
{
    if (Laser != None)
        Laser.Destroy();

    KillLaserDot();

    Super.Destroyed();
}


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    LaserBatteryClass=class'Weapon_G5Bazooka_LaserBattery'
	LaserOnSound=Sound'BWKF_WD001_M806_SN.M806.M806LSight'
    LaserOffSound=Sound'BWKF_WD001_M806_SN.M806.M806LSight'
	HatchSound=(Sound=Sound'BWKF_WD002_G5B_SN.G5.G5-Lever',Volume=1.000000,Radius=24.000000,Slot=SLOT_None,Pitch=1.000000,bAtten=True)
	EmptyLoopLoadSound=(Sound=Sound'BWKF_WD002_G5B_SN.G5.G5-LoadHatch',Volume=1.000000,Radius=24.000000,Slot=SLOT_Misc,Pitch=1.000000,bAtten=True)
	
	FireModeClass(0)=Class'BW_WD002_KF.Weapon_G5Bazooka_PrimaryFire'
    FireModeClass(1)=Class'BW_WD002_KF.Weapon_G5Bazooka_SecondaryFire'
    MeleeFireClass=Class'BW_WD002_KF.Weapon_G5Bazooka_MeleeFire'
    PickupClass=Class'BW_WD002_KF.Weapon_G5Bazooka_Pickup'
    AttachmentClass=Class'BW_WD002_KF.Weapon_G5Bazooka_Attachment'

    WeaponReloadAnim=Reload_Shotgun
    ItemName="G5 Missile Launcher"
    Description="Based on the original design by the legendary maniac Pirate, Var Dehidra, the G5 has undergone many alterations to become what it is today. The original bandit version was constructed by Var Dehidra to blast open armored cash transportation vehicles. Its name is derived from one of Dehidra's favourite targets, the G5 CTV 4x. It is now a very deadly weapon, used to destroy everything from tanks and structures to Skrith hordes and aircraft. The bombardement attack is a recent addition, replacing the original, primitive heat seeking function that caused it to target CTVs or backfire on the pirates' own craft, provided mainly for use in outdoor environments to destroy all manner of moving targets. The latest model also features a laser-painter device, allowing the user to guide the rocket wherever they wish."
	
    MagCapacity=2

    Mesh=Mesh'BWKF_WD002_G5B_A.G5B_FP_Mesh'
    bShovelLoadPrimary=True

    WeaponModes(0)=(ModeName="Rocket",ModeID="WM_SemiAuto",Value=1.000000)
    WeaponModes(1)=(ModeName="Mortar",ModeID="WM_SemiAuto",Value=1.000000)
    WeaponModes(2)=(ModeName="Mortar Priority: High Value",ModeID="WM_SemiAuto",Value=1.000000,bUnavailable=True)
    WeaponModes(3)=(ModeName="Mortar Priority: Proximity",ModeID="WM_SemiAuto",Value=1.000000,bUnavailable=True)

    bShowAmmoAsRounds=True
	bHasLaser=True
	LaserToggleAnim="LightOnOff"

    CurrentWeaponMode=0

    Priority=9
    InventoryGroup=4
    GroupOffset=4
    Weight=9.000000
    bModeZeroCanDryFire=True

    PlayerIronSightFOV=35
    ZoomTime=0.45
    FastZoomOutTime=0.35
    bHasAimingMode=True
	PutDownTime=0.600000

    ShovelReloadStartAnimation=ReloadStart
    ShovelReloadEmptyStartAnimation=ReloadStartEmpty
    ShovelReloadEmptyLoopAnimation=ReloadLoopEmpty
    ShovelReloadLoopAnimation=ReloadLoop
    ShovelReloadEndAnimation=ReloadFinish
    bShovelLoadEmptyStart=True
	bShovelLoadEmptyLoop=True

    HudImage=Texture'BWKF_WD002_G5B_T.Icons.MedIcon_G5_Unselected'
    SelectedHudImage=Texture'BWKF_WD002_G5B_T.Icons.MedIcon_G5_Selected'
    TraderInfoTexture=Texture'BWKF_WD002_G5B_T.Icons.MedIcon_G5'
	
	AmmoIcon=Texture'BWKF_WD002_G5B_T.Icons.Hud_G5Rocket'

    DrawScale=0.300000
    PlayerViewOffset=(X=10.000000,Y=8.000000,Z=-2.000000)
    SelectSoundRef="BWKF_WD002_G5B_SN.G5.G5-Pullout"
    PulloutSound=(Sound=Sound'BWKF_WD002_G5B_SN.G5.G5-Pullout',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
    PutAwaySound=(Sound=Sound'BWKF_WD002_G5B_SN.G5.G5-Putaway',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)

    WeaponInertiaADSScale=0.01
    BobDamping=0.5

    ClipInSound=(Sound=Sound'BWKF_WD002_G5B_SN.G5.G5-Load')

    bScoped=True
    ScopeTextureOverlay=Texture'BWKF_WD002_G5B_T.Scope.G5ScopeView'
    ScopeMaskMaterial=Texture'BWKF_WD002_G5B_T.Scope.G5ScopeViewRender'
    ScopeFallbackMaterial=Combiner'KF_Weapons_Trip_T.CBLens_cmb'
    ScopeLensMaterialID=2
    ScopePortalFOV=15.0
    ScopePortalFOVHigh=15.0
}