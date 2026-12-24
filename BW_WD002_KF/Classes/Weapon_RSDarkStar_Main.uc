class Weapon_RSDarkStar_Main extends BallisticWeapon;

var bool bSightFXScaled;
var() BUtil.FullSound StaffOpenSound;
var() BUtil.FullSound StaffCloseSound;
var bool bChainsawEnding;

var Weapon_RSDarkStar_FlameControl FireControl;

var Weapon_RSDarkStar_ChainsawPanner ChainsawPanner;
var float ChainSpeed;

var bool bChainsawPanAccelerating;
var bool bChainsawPanDecelerating;

var() float ChainsawPanAcceleration;
var() float ChainsawPanDeceleration;
var() float ChainsawPanMaxSpeed;

var() BUtil.FullSound DevilWithinActivateSound;
var Weapon_RSDarkStar_RampageGlow RampageGlow;

replication
{
    reliable if (Role == ROLE_Authority)
        FireControl;

    reliable if (Role < ROLE_Authority)
        ServerRequestChainsawEnd, ServerRequestDarkStarReload;
}

simulated function Notify_StaffOpen()
{
    class'BUtil'.static.PlayFullSound(self, StaffOpenSound, true);
}

simulated function Notify_StaffClose()
{
    class'BUtil'.static.PlayFullSound(self, StaffCloseSound, true);
}

simulated function StartDevilWithinWeaponGlow()
{
    if (Level.NetMode == NM_DedicatedServer
        || !Instigator.IsLocallyControlled()
        || RampageGlow != None)
        return;

    RampageGlow = Spawn(
        class'BW_WD002_KF.Weapon_RSDarkStar_RampageGlow',
        self
    );

    if (RampageGlow == None)
        return;

    class'BallisticEmitter'.static.ScaleEmitter(
        RampageGlow,
        DrawScale
    );

    RampageGlow.SetDrawScale(DrawScale);
    AttachToBone(RampageGlow, 'tip');
}

simulated function StopDevilWithinWeaponGlow()
{
    if (RampageGlow != None)
    {
        RampageGlow.Destroy();
        RampageGlow = None;
    }
}

simulated function BringUp(optional Weapon PrevWeapon)
{
    if (SightFX == None)
        bSightFXScaled = false;

    Super.BringUp(PrevWeapon);

    if (SightFX != None && !bSightFXScaled)
    {
        class'BallisticEmitter'.static.ScaleEmitter(Emitter(SightFX), 0.3);
        bSightFXScaled = true;
    }
}


//=============================================================================
// TICK
//=============================================================================

simulated event Tick(float DT)
{
    Super.Tick(DT);

    if (MeleeFireMode != None)
        Weapon_RSDarkStar_MeleeFire(MeleeFireMode).UpdateChainsaw(DT);

    if (bChainsawPanAccelerating)
    {
        ChainSpeed = FMin(
            ChainSpeed + ChainsawPanAcceleration * DT,
            ChainsawPanMaxSpeed
        );
    }
    else if (bChainsawPanDecelerating)
    {
        ChainSpeed = FMax(
            ChainSpeed - ChainsawPanDeceleration * DT,
            0.0
        );

        if (ChainSpeed <= 0.0)
            bChainsawPanDecelerating = false;
    }

    if (ChainsawPanner != None)
        ChainsawPanner.PanRate = -ChainSpeed;
}

//=============================================================================
// CHAINSAW TEXTURE CONTROL
//=============================================================================

simulated function StartChainsawPan()
{
    bChainsawPanAccelerating = true;
    bChainsawPanDecelerating = false;
}

simulated function HoldChainsawPan()
{
    bChainsawPanAccelerating = false;
    bChainsawPanDecelerating = false;
}

simulated function SlowChainsawPan()
{
    bChainsawPanAccelerating = false;
    bChainsawPanDecelerating = true;
}

simulated function StopChainsawPan()
{
    bChainsawPanAccelerating = false;
    bChainsawPanDecelerating = false;

    ChainSpeed = 0.0;

    if (ChainsawPanner != None)
        ChainsawPanner.PanRate = 0.0;
}

//=============================================================================
// DARK STAR CHAINSAW NOTIFIERS
//=============================================================================

simulated function Notify_SwipePointStart()
{
    HoldChainsawPan();

    if (MeleeFireMode != None)
        Weapon_RSDarkStar_MeleeFire(MeleeFireMode).StartChainsawAttack();
}

simulated function Notify_SwipePointEnd()
{
    if (MeleeFireMode != None)
        Weapon_RSDarkStar_MeleeFire(MeleeFireMode).EndChainsawAttack();

    SlowChainsawPan();
}

//=============================================================================
// CHAINSAW STATE
//=============================================================================

simulated function bool IsChainsawSequenceActive()
{
    return Weapon_RSDarkStar_MeleeFire(MeleeFireMode) != None
        && (
            Weapon_RSDarkStar_MeleeFire(MeleeFireMode).bChainsawRunning
            || bChainsawEnding
        );
}

simulated function BeginChainsawEnd()
{
    local Weapon_RSDarkStar_MeleeFire MF;

    if (bChainsawEnding)
        return;

    MF = Weapon_RSDarkStar_MeleeFire(MeleeFireMode);

    if (MF == None || !MF.bChainsawRunning)
        return;

    bChainsawEnding = true;

    MF.StopChainsawAttack(true);

    if (Role < ROLE_Authority)
        ServerRequestChainsawEnd();

    if (Mesh != None && HasAnim(MF.ChainsawEndAnim))
        PlayAnim(MF.ChainsawEndAnim, 1.0, 0.0);
}

function ServerRequestDarkStarReload()
{
    if (Role == ROLE_Authority && MagAmmoRemaining < 1)
        ReloadMeNow();
}

function ServerRequestChainsawEnd()
{
    if (Role == ROLE_Authority)
        BeginChainsawEnd();
}

simulated function FinishChainsawEnd()
{
    local Weapon_RSDarkStar_MeleeFire MF;

    if (!bChainsawEnding)
        return;

    MF = Weapon_RSDarkStar_MeleeFire(MeleeFireMode);

    bChainsawEnding = false;

    if (MeleeFireMode != None)
    {
        MeleeFireMode.bIsFiring = false;
        MeleeFireMode.HoldTime = 0.0;
        MeleeFireMode.HoldStartTime = 0.0;
    }

    MeleeState = MS_Strike;

    MeleeStrikeFinished();

    if (MF != None)
    {
        MF.bMeleeHolding = false;
        MF.bMeleeStrikeAnimationPlayed = false;
        MF.HoldTime = 0.0;
        MF.HoldStartTime = 0.0;
    }

    // Resume a weapon switch requested during the chainsaw sequence.
    if (Instigator != None && Instigator.PendingWeapon != None)
        PutDown();

    StopChainsawPan();
}

//=============================================================================
// AMMO
//=============================================================================

function bool ConsumeAmmo(int Mode, float Load, optional bool bAmountNeededIsMax)
{
    local bool bResult;

    bResult = Super.ConsumeAmmo(Mode, Load, bAmountNeededIsMax);

    if (bResult && Mode == 0 && Load > 1)
        MagAmmoRemaining -= int(Load) - 1;

    return bResult;
}

//=============================================================================
// CHAINSAW INTERACTION BLOCK
//=============================================================================

simulated function bool HandleChainsawInteraction()
{
    if (!IsChainsawSequenceActive())
        return false;

    if (!bChainsawEnding)
        BeginChainsawEnd();

    return true;
}

//=============================================================================
// CHAINSAW INPUT INTERCEPTION
//=============================================================================

simulated function bool StartFire(int Mode)
{
    if (HandleChainsawInteraction())
        return false;

    // Alt-fire with an empty magazine requests a normal reload.
    if (Mode == 1 && MagAmmoRemaining < 1)
    {
        if (Role < ROLE_Authority)
            ServerRequestDarkStarReload();
        else
            ReloadMeNow();

        return false;
    }

    return Super.StartFire(Mode);
}

exec function ReloadMeNow()
{
    if (HandleChainsawInteraction())
        return;

    Super.ReloadMeNow();
}

exec simulated function MeleeHold()
{
    if (HandleChainsawInteraction())
        return;

    Super.MeleeHold();
}

simulated function LightFire()
{
    HandleChainsawInteraction();
    Super.LightFire();
}

simulated exec function ToggleIronSights()
{
    if (HandleChainsawInteraction())
        return;

    Super.ToggleIronSights();
}

simulated exec function IronSightZoomIn()
{
    if (HandleChainsawInteraction())
        return;

    Super.IronSightZoomIn();
}

//=============================================================================
// DARK STAR FLAME CONTROL AND CHAINSAW PANNER
//=============================================================================

simulated function PostNetBeginPlay()
{
    local Weapon_RSDarkStar_FlameControl FC;

    Super.PostNetBeginPlay();

    // Initialise the chainsaw texture panner.
    if (ChainsawPanner == None)
    {
        ChainsawPanner = Weapon_RSDarkStar_ChainsawPanner(Level.ObjectPool.AllocateObject(class'Weapon_RSDarkStar_ChainsawPanner'));

        if (ChainsawPanner != None)
        {
            ChainsawPanner.Material = Skins[4];
            Skins[4] = ChainsawPanner;
        }
    }

    // Existing FlameControl initialisation.
    if (Role == ROLE_Authority && FireControl == None)
    {
        foreach DynamicActors(class'Weapon_RSDarkStar_FlameControl', FC)
        {
            if (FC.Class == class'Weapon_RSDarkStar_FlameControl')
            {
                FireControl = FC;
                return;
            }
        }

        FireControl = Spawn(class'Weapon_RSDarkStar_FlameControl');
    }
}

function Weapon_RSDarkStar_FlameControl GetFireControl()
{
    return FireControl;
}

simulated function PlayDevilWithinActivateSound()
{
    class'BUtil'.static.PlayFullSound(self, DevilWithinActivateSound, true);
}

//=============================================================================
// ANIMATION END
//=============================================================================

simulated event AnimEnd(int Channel)
{
    local name AnimName;
    local float Frame, Rate;
    local Weapon_RSDarkStar_MeleeFire MF;

    GetAnimParams(Channel, AnimName, Frame, Rate);

    if (Channel == 0)
    {
        MF = Weapon_RSDarkStar_MeleeFire(MeleeFireMode);

        if (MF != None)
        {
            if (AnimName == MF.ChainsawPreLoopAnim)
            {
                if (!bChainsawEnding && MF.bChainsawRunning)
                {
                    LoopAnim(MF.ChainsawLoopAnim, MF.FireAnimRate, 0.0);
                    return;
                }
            }

            if (AnimName == MF.ChainsawLoopAnim)
            {
                if (!bChainsawEnding && MF.bChainsawRunning)
                {
                    LoopAnim(MF.ChainsawLoopAnim, MF.FireAnimRate, 0.0);
                    return;
                }
            }

            if (AnimName == MF.ChainsawEndAnim)
            {
                FinishChainsawEnd();
                return;
            }
        }

        if (AnimName == 'SecFireLoop' &&
            FireMode[1] != None &&
            FireMode[1].IsFiring() &&
            MagAmmoRemaining > 0)
        {
            LoopAnim('SecFireLoop', FireMode[1].FireAnimRate, 0.0);
            return;
        }
    }

    Super.AnimEnd(Channel);
}

//=============================================================================
// PUT DOWN
//=============================================================================

simulated function bool PutDown()
{
    if (HandleChainsawInteraction())
        return false;

    if (!Super.PutDown())
        return false;

    StopDevilWithinWeaponGlow();

    AmbientSound = None;

    return true;
}

function DropFrom(vector StartLocation)
{
    StopDevilWithinWeaponGlow();

    Super.DropFrom(StartLocation);
}

simulated event Destroyed()
{
    StopDevilWithinWeaponGlow();

    Super.Destroyed();
}

simulated function ClientReload()
{
    local float SavedReloadAnimRate;
    local BW_PlayerReplicationInfo BWPRI;

    SavedReloadAnimRate = ReloadAnimRate;

    if (Instigator != None)
        BWPRI = BW_PlayerReplicationInfo(Instigator.PlayerReplicationInfo);

    if (BWPRI != None && BWPRI.bDarkRampageActivate)
        ReloadAnimRate *= 1.25;

    Super.ClientReload();

    ReloadAnimRate = SavedReloadAnimRate;
}

//=============================================================================
// FOV CONVERSION
//=============================================================================

simulated function vector ConvertFOVs(vector InVec, float InFOV, float OutFOV, float Distance)
{
    local vector ViewLoc, OutVec, Dir, X, Y, Z;
    local rotator ViewRot;

    ViewLoc = Instigator.Location + Instigator.EyePosition();
    ViewRot = Instigator.GetViewRotation();
    Dir = InVec - ViewLoc;

    GetAxes(ViewRot, X, Y, Z);

    OutVec.X = Distance / Tan(OutFOV * PI / 360);
    OutVec.Y = (Dir dot Y) * (Distance / Tan(InFOV * PI / 360)) / (Dir dot X);
    OutVec.Z = (Dir dot Z) * (Distance / Tan(InFOV * PI / 360)) / (Dir dot X);
    OutVec = OutVec >> ViewRot;

    return OutVec + ViewLoc;
}

//=============================================================================
// RENDER OVERLAYS
//=============================================================================

simulated event RenderOverlays(Canvas C)
{
    local Weapon_RSDarkStar_Attachment DarkAttachment;
    local Weapon_RSDarkStar_Spray Flame;

    Super.RenderOverlays(C);

    if (bBWThirdPersonCamera)
        return;

    if (Instigator == None || Instigator.Controller == None)
        return;

    DarkAttachment = Weapon_RSDarkStar_Attachment(ThirdPersonActor);

    if (DarkAttachment == None || DarkAttachment.Flame == None)
        return;

    Flame = DarkAttachment.Flame;

    Flame.SetLocation(ConvertFOVs(GetEffectStart(), DisplayFOV, Instigator.Controller.FovAngle, 32));
    Flame.SetRotation(Instigator.GetViewRotation());

    C.DrawActor(Flame, false, false, Instigator.Controller.FovAngle);
}

//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    DevilWithinActivateSound=(Sound=Sound'BWKF_WD002_RSDS_SN.RSDS.Dark-ImmolateIgnite',Volume=1.000000,Radius=24.000000,Slot=SLOT_None,Pitch=1.000000,bAtten=True)
	
	ChainsawPanAcceleration=20.0
	ChainsawPanDeceleration=10.0
	ChainsawPanMaxSpeed=40.0

    FireModeClass(0)=Class'BW_WD002_KF.Weapon_RSDarkStar_PrimaryFire'
    FireModeClass(1)=Class'BW_WD002_KF.Weapon_RSDarkStar_SecondaryFire'
    MeleeFireClass=Class'BW_WD002_KF.Weapon_RSDarkStar_MeleeFire'
    PickupClass=Class'BW_WD002_KF.Weapon_RSDarkStar_Pickup'
    AttachmentClass=Class'BW_WD002_KF.Weapon_RSDarkStar_Attachment'

    SelectSoundRef="BWKF_WD002_RSDS_SN.RSDS.Dark-Pullout"
    PulloutSound=(Sound=Sound'BWKF_WD002_RSDS_SN.RSDS.Dark-Pullout',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
    PutAwaySound=(Sound=Sound'BWKF_WD002_RSDS_SN.RSDS.Dark-Putaway',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
    ClipOutSound=(Sound=Sound'BWKF_WD002_RSDS_SN.RSDS.Dark-GemOut')
    ClipInSound=(Sound=Sound'BWKF_WD002_RSDS_SN.RSDS.Dark-GemHit')
    ClipHitSound=(Sound=Sound'BWKF_WD002_RSDS_SN.RSDS.Dark-GemIn')
    StaffOpenSound=(Sound=Sound'BWKF_WD002_RSDS_SN.RSDS.Dark-Open',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
    StaffCloseSound=(Sound=Sound'BWKF_WD002_RSDS_SN.RSDS.Dark-Close',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)

    BobDamping=0.2

    WeaponReloadAnim=Reload_Flamethrower
    ItemName="Dark Star"
    Description="Towards the end of the first war, the UTC launched a fierce assault on the substantial Skrith facility set up just outside the rim of the large crater in secter-547b on a distant outworld planet. The skrith facility appeared to be a kind of temple combined with a mine where extensive excavations had been taking place. Deep below the temple, the UTC discovered ruins of an ancient alien city. In the deepest recesses of the Skrith excavation, they found a very strange artifact in the middle of being extracted from solid, fused stone. The artifact was then fully extracted and analysed by UTC scientists. Is was made of an incredibly strong material and, judging by its design, it seemed to be an ancient alien weapon. Despite countless tests, they failed to access the device's internal mechanisms or gain any further useful information."

    MagCapacity=80

    Mesh=Mesh'BWKF_WD002_RSDS_A.DarkStar_FP_Mesh'

    WeaponModes(0)=(ModeName="Slow Bolts",ModeID="WM_FullAuto")
    WeaponModes(1)=(ModeName="Rapid Bolts",ModeID="WM_FullAuto")
    WeaponModes(2)=(ModeName="Fire Bomb",ModeID="WM_FullAuto")
    CurrentWeaponMode=0

    Priority=10
    InventoryGroup=4
    GroupOffset=6
    Weight=10.000000
    bModeZeroCanDryFire=True
    SellValue=800

    PlayerIronSightFOV=65
    ZoomTime=0.6
    FastZoomOutTime=0.3
    bHasAimingMode=True
    WeaponInertiaADSScale=0.005

    HudImage=Texture'BWKF_WD002_RSDS_T.Icons.MedIcon_DarkStar_Unselected'
    SelectedHudImage=Texture'BWKF_WD002_RSDS_T.Icons.MedIcon_DarkStar_Selected'
    TraderInfoTexture=Texture'BWKF_WD002_RSDS_T.Icons.MedIcon_DarkStar'

    PlayerViewOffset=(X=8.000000,Y=5.000000,Z=-5.000000)
    DrawScale=0.3
    SightFXClass=Class'BW_WD002_KF.Weapon_RSDarkStar_CoverGlow'
    SightFXBone="Crystal"
	AmmoIcon=Texture'BWKF_WD002_RSDS_T.Icons.Hud_DarkCrystal'
	HUDDarkSoulIcon=Texture'BWKF_WD002_RSDS_T.Icons.Hud_DarkSoul'

    bIsTier2Weapon=True
	
    Skins(2)=Shader'BWKF_WD002_RSDS_T.DarkStar.DarkStar-Shiny'
    Skins(3)=Shader'BWKF_WD002_RSDS_T.DarkStar.DarkStarDiamond_SD'
    Skins(4)=Texture'BWKF_Core_T.DarkStar.DarkStarChain'
}