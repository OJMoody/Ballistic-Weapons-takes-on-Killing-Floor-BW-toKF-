class Weapon_G5Bazooka_Attachment extends BallisticAttachment;

var bool bLaserOn;

var Weapon_G5Bazooka_LaserActor Laser;
var Rotator LaserRot;

var BallisticEmitter BackFlash3rd;
var() class<BallisticEmitter> BackFlashClass;

replication
{
    reliable if (Role == ROLE_Authority)
        bLaserOn;

    unreliable if (Role == ROLE_Authority)
        LaserRot;
}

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

    // Server maintains the player's aim direction.
    if (bLaserOn &&
        Role == ROLE_Authority &&
        Instigator != None)
    {
        LaserRot = Instigator.GetViewRotation();
    }

    if (Level.NetMode == NM_DedicatedServer)
        return;

    // Create the third-person laser actor.
    if (Laser == None)
    {
        Laser = Spawn(
            class'Weapon_G5Bazooka_LaserActor',
            ,
            ,
            Location
        );
    }

    // Hide the beam when it should not be visible.
    if (!bLaserOn ||
        Instigator == None ||
        (Instigator.IsFirstPerson() &&
        (BallisticWeapon(Instigator.Weapon) == None ||
        !BallisticWeapon(Instigator.Weapon).bBWThirdPersonCamera)) ||
        Instigator.DrivenVehicle != None)
    {
        if (Laser != None)
            Laser.bHidden = true;

        return;
    }

    if (Laser == None)
        return;

    if (Laser.bHidden)
        Laser.bHidden = false;

    // Trace direction follows the player's view.
    Start = Instigator.Location + Instigator.EyePosition();
    X = LaserRot;

    // Laser origin on the G5 third-person mesh.
    Loc = GetBoneCoords('laser').Origin;

    End = Start + Vector(X) * 5000;

    Other = Trace(
        HitLocation,
        HitNormal,
        End,
        Start,
        true
    );

    if (Other == None)
        HitLocation = End;

    // Position and scale the third-person beam.
    Laser.SetLocation(Loc);
    Laser.SetRotation(Rotator(HitLocation - Loc));

    Scale3D.X = VSize(HitLocation - Loc) / 128;
    Scale3D.Y = 1.0;
    Scale3D.Z = 1.0;

    Laser.SetDrawScale3D(Scale3D);
}

simulated function DoFlashEmitter()
{
    // Preserve the standard front muzzle flash.
    Super.DoFlashEmitter();

    // Create the rear backblast emitter.
    if (BackFlash3rd == None)
    {
        if (BackFlashClass == None)
            return;

        BackFlash3rd = Spawn(BackFlashClass);

        if (BackFlash3rd == None)
            return;

        // Scale the actual particle emitter.
        class'BallisticEmitter'.static.ScaleEmitter(
			BackFlash3rd,
			0.5
		);

        BackFlash3rd.SetDrawScale(0.5);

        AttachToBone(BackFlash3rd, 'tip2');
    }

    // Trigger the rear backblast.
    BackFlash3rd.SpawnParticle(1);
}

simulated event ThirdPersonEffects()
{
    local PlayerController PC;

    if (Level.NetMode == NM_DedicatedServer)
        return;

    ProcessThirdPersonHitEffects();

    if (FlashCount > 0)
    {
        // Preserve primary-fire third-person animations.
        // Suppress only secondary-fire animations.
        if (FiringMode == 0 && KFPawn(Instigator) != None)
            KFPawn(Instigator).StartFiringX(false, bRapidFire);

        if (bDoFiringEffects)
        {
            PC = Level.GetLocalPlayerController();

            if ((Level.TimeSeconds - LastRenderTime > 0.2) && (Instigator.Controller != PC))
                return;

            if (FiringMode == 0)
				WeaponLight();

            if (FiringMode == 0)
				DoFlashEmitter();

            EjectBrass();
        }
    }
    else
    {
        GotoState('');

        if (KFPawn(Instigator) != None)
            KFPawn(Instigator).StopFiring();
    }
}

simulated function Destroyed()
{
    if (Laser != None)
        Laser.Destroy();

    if (BackFlash3rd != None)
        BackFlash3rd.Destroy();

    Super.Destroyed();
}


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    Mesh=SkeletalMesh'BWKF_WD002_G5B_A.G5B_TP_Mesh'
	DrawScale=0.230000

    mMuzFlashClass=Class'BW_WD002_KF.Weapon_G5Bazooka_FlashEmitter'
    mMuzFlashScale=1.000000
	BackFlashClass=Class'BW_WD002_KF.Weapon_G5Bazooka_FlashEmitterRear'

    SplashEffect=Class'BulletSplashEmitter'
	RelativeRotation=(Pitch=4096,Yaw=-24576)
	RelativeLocation=(y=-10.000000,Z=8.000000)

    LightType=LT_Pulse
    LightRadius=0.000000
    CullDistance=5000.000000

    //=======================================================================
    // THIRD PERSON ANIMATIONS
    //=======================================================================

    IdleRestAnim=HAMR_BW_Idle
    IdleCrouchAnim=HAMR_BW_CHIdle
    IdleSwimAnim=Swim_Tread
    IdleChatAnim=HAMR_BW_Idle
	IdleWeaponAnim=HAMR_BW_Idle
    IdleHeavyAnim=HAMR_BW_Idle
    IdleRifleAnim=HAMR_BW_Idle

	
	MovementAnims(0)=HAMR_BW_JogF
    MovementAnims(1)=HAMR_BW_JogB
    MovementAnims(2)=HAMR_BW_JogL
    MovementAnims(3)=HAMR_BW_JogR
    CrouchAnims(0)=HAMR_BW_CHWalkF
    CrouchAnims(1)=HAMR_BW_CHWalkB
    CrouchAnims(2)=HAMR_BW_CHWalkL
    CrouchAnims(3)=HAMR_BW_CHWalkR
    WalkAnims(0)=HAMR_BW_WalkF
    WalkAnims(1)=HAMR_BW_WalkB
    WalkAnims(2)=HAMR_BW_WalkL
    WalkAnims(3)=HAMR_BW_WalkR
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
    TurnRightAnim=HAMR_BW_TurnR
    TurnLeftAnim=HAMR_BW_TurnL
    CrouchTurnRightAnim=HAMR_BW_CHTurnR
    CrouchTurnLeftAnim=HAMR_BW_CHTurnL
    FireAnims(0)=HAMR_BW_Fire
    FireAnims(1)=HAMR_BW_Fire
    FireAnims(2)=HAMR_BW_Fire
    FireAnims(3)=HAMR_BW_Fire
    FireAltAnims(0)=HAMR_BW_Fire
    FireAltAnims(1)=HAMR_BW_Fire
    FireAltAnims(2)=HAMR_BW_Fire
    FireAltAnims(3)=HAMR_BW_Fire
    FireCrouchAnims(0)=HAMR_BW_CHFire
    FireCrouchAnims(1)=HAMR_BW_CHFire
    FireCrouchAnims(2)=HAMR_BW_CHFire
    FireCrouchAnims(3)=HAMR_BW_CHFire
    FireCrouchAltAnims(0)=HAMR_BW_CHFire
    FireCrouchAltAnims(1)=HAMR_BW_CHFire
    FireCrouchAltAnims(2)=HAMR_BW_CHFire
    FireCrouchAltAnims(3)=HAMR_BW_CHFire
    HitAnims(0)=HAMR_BW_HitF
    HitAnims(1)=HAMR_BW_HitB
    HitAnims(2)=HAMR_BW_HitL
    HitAnims(3)=HAMR_BW_HitR
    PostFireBlendStandAnim=HAMR_BW_Blend
    PostFireBlendCrouchAnim=HAMR_BW_CHBlend
}