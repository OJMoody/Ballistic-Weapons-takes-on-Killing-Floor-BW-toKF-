class Weapon_Mod7Rifle_Attachment extends BallisticAttachment;

//=============================================================================
// LASER
//=============================================================================

var bool bLaserOn;
var bool bOldLaserOn;

var BallisticLaserActor_TPStandard Laser;
var Rotator LaserRot;

var Weapon_MOD7Rifle_Main myWeap;


//=============================================================================
// REPLICATION
//=============================================================================

replication
{
    reliable if (Role == ROLE_Authority)
        bLaserOn;

    unreliable if (Role == ROLE_Authority)
        LaserRot;
}


//=============================================================================
// INITIALIZATION
//=============================================================================

function InitFor(Inventory I)
{
    Super.InitFor(I);

    if (Weapon_MOD7Rifle_Main(I) != None)
        myWeap = Weapon_MOD7Rifle_Main(I);
}

//=============================================================================
// THIRD PERSON FIRE
//=============================================================================

simulated function ThirdPersonEffects()
{
	Super.ThirdPersonEffects();
}

//=============================================================================
// LASER
//=============================================================================

simulated function Tick(float DT)
{
    local Vector HitLocation;
    local Vector Start;
    local Vector End;
    local Vector HitNormal;
    local Vector Scale3D;
    local Vector Loc;

    local Rotator X;
    local Actor Other;

    Super.Tick(DT);

    //=========================================================================
    // SERVER AIM DIRECTION
    //=========================================================================

    if (bLaserOn &&
        Role == ROLE_Authority &&
        Instigator != None)
    {
        LaserRot =
            Instigator.GetViewRotation();
    }

    //=========================================================================
    // DEDICATED SERVER
    //=========================================================================

    if (Level.NetMode == NM_DedicatedServer)
        return;

    //=========================================================================
    // CREATE LASER
    //=========================================================================

    if (Laser == None)
    {
        Laser = Spawn(class'BallisticLaserActor_TPStandard',,,Location);
    }

    if (bLaserOn != bOldLaserOn)
        bOldLaserOn = bLaserOn;

    //=========================================================================
    // HIDE LASER WHEN NOT REQUIRED
    //=========================================================================

	if (!bLaserOn || Instigator == None || (Instigator.IsFirstPerson() && (myWeap == None || !myWeap.bBWThirdPersonCamera)) || Instigator.DrivenVehicle != None)
	{
		if (Laser != None)
			Laser.bHidden = true;

		return;
	}

    if (Laser.bHidden)
        Laser.bHidden = false;

    //=========================================================================
    // TRACE START
    //=========================================================================

    if (Instigator != None)
    {
        Start =
            Instigator.Location +
            Instigator.EyePosition();
    }
    else
    {
        Start = Location;
    }

    X = LaserRot;

    //=========================================================================
    // LASER ORIGIN
    //=========================================================================

    Loc =
        GetBoneCoords('laserPoint').Origin;

    //=========================================================================
    // TRACE END
    //=========================================================================

    End =
        Start +
        Vector(X) *
        5000;

    //=========================================================================
    // TRACE
    //=========================================================================

    Other = Trace(
        HitLocation,
        HitNormal,
        End,
        Start,
        true
    );

    if (Other == None)
        HitLocation = End;

    //=========================================================================
    // DRAW LASER
    //=========================================================================

    Laser.SetLocation(Loc);

    Laser.SetRotation(
        Rotator(HitLocation - Loc)
    );

    Scale3D.X =
        VSize(HitLocation - Loc) /
        128;

    Scale3D.Y = 1.000000;
    Scale3D.Z = 1.000000;

    Laser.SetDrawScale3D(Scale3D);
}


//=============================================================================
// CLEANUP
//=============================================================================

simulated function Destroyed()
{
    if (Laser != None)
        Laser.Destroy();

    Super.Destroyed();
}


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    Mesh=SkeletalMesh'BWKF_WD007_MOD7_A.MOD7X_TP_Mesh'
	DrawScale=1.000000

    mMuzFlashClass=Class'BW_WD007_KF.Weapon_Mod7Rifle_FlashEmitter'
    mMuzFlashScale=0.400000

    mTracerClass=Class'BW_WD007_KF.Weapon_Mod7Rifle_TraceEmitter'
    mShellCaseEmitterClass=Class'BW_WD007_KF.Weapon_Mod7Rifle_Brass'
    SplashEffect=Class'BulletSplashEmitter'

    LightType=LT_Pulse
    LightRadius=0.000000
    CullDistance=5000.000000

    //=======================================================================
    // THIRD PERSON ANIMATIONS
    //=======================================================================

	MovementAnims(0)=JogF_Winchester
    MovementAnims(1)=JogB_Winchester
    MovementAnims(2)=JogL_Winchester
    MovementAnims(3)=JogR_Winchester
    CrouchAnims(0)=CHwalkF_Winchester
    CrouchAnims(1)=CHwalkB_Winchester
    CrouchAnims(2)=CHwalkL_Winchester
    CrouchAnims(3)=CHwalkR_Winchester
    WalkAnims(0)=WalkF_Winchester
    WalkAnims(1)=WalkB_Winchester
    WalkAnims(2)=WalkL_Winchester
    WalkAnims(3)=WalkR_Winchester
    AirStillAnim=JumpF_Mid
    AirAnims(0)=JumpF_Mid
    AirAnims(1)=JumpF_Mid
    AirAnims(2)=JumpL_Mid
    AirAnims(3)=JumpR_Mid
    TakeoffStillAnim=JumpF_Takeoff
    TakeoffAnims(0)=JumpF_Takeoff
    TakeoffAnims(1)=JumpF_Takeoff
    TakeoffAnims(2)=JumpL_Takeoff
    TakeoffAnims(3)=JumpR_Takeoff
    LandAnims(0)=JumpF_Land
    LandAnims(1)=JumpF_Land
    LandAnims(2)=JumpL_Land
    LandAnims(3)=JumpR_Land

    TurnRightAnim=TurnR_Winchester
    TurnLeftAnim=TurnL_Winchester
    CrouchTurnRightAnim=CH_TurnR_Winchester
    CrouchTurnLeftAnim=CH_TurnL_Winchester
    IdleRestAnim=Idle_Winchester//Idle_Rest
    IdleCrouchAnim=CHIdle_Winchester
    IdleSwimAnim=Swim_Tread
    IdleWeaponAnim=Idle_Winchester//Idle_Rifle
    IdleHeavyAnim=Idle_Winchester//Idle_Biggun
    IdleRifleAnim=Idle_Winchester//Idle_Rifle
    IdleChatAnim=Idle_Winchester
    FireAnims(0)=Fire_Winchester
    FireAnims(1)=Fire_Winchester
    FireAnims(2)=Fire_Winchester
    FireAnims(3)=Fire_Winchester
    FireAltAnims(0)=Fire_Winchester
    FireAltAnims(1)=Fire_Winchester
    FireAltAnims(2)=Fire_Winchester
    FireAltAnims(3)=Fire_Winchester
    FireCrouchAnims(0)=CHFire_Winchester
    FireCrouchAnims(1)=CHFire_Winchester
    FireCrouchAnims(2)=CHFire_Winchester
    FireCrouchAnims(3)=CHFire_Winchester
    FireCrouchAltAnims(0)=CHFire_Winchester
    FireCrouchAltAnims(1)=CHFire_Winchester
    FireCrouchAltAnims(2)=CHFire_Winchester
    FireCrouchAltAnims(3)=CHFire_Winchester
    HitAnims(0)=HitF_Winchester
    HitAnims(1)=HitB_Winchester
    HitAnims(2)=HitL_Winchester
    HitAnims(3)=HitR_Winchester
    PostFireBlendStandAnim=Blend_Winchester
    PostFireBlendCrouchAnim=CHBlend_Winchester
}