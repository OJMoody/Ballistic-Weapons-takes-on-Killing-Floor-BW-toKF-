class Weapon_RSDarkStar_Attachment extends BallisticAttachment;

var Weapon_RSDarkStar_Spray Flame;
var float SprayLastUpdateTime;
var Weapon_RSDarkStar_FireHit FlameHitFX;


//=============================================================================
// MUZZLE FLASH
//=============================================================================

simulated function DoFlashEmitter()
{
    local class<Emitter> FlashClass;
    local Weapon_RSDarkStar_Main DarkWeapon;

    if (FiringMode == 1)
        FlashClass = class'Weapon_RSDarkStar_FlashEmitterFlame';
    else
    {
        DarkWeapon = Weapon_RSDarkStar_Main(Instigator.Weapon);

        if (DarkWeapon != None && DarkWeapon.CurrentWeaponMode == 1)
            FlashClass = class'Weapon_RSDarkStar_FlashEmitterFast';
        else
            FlashClass = class'Weapon_RSDarkStar_FlashEmitterSlow';
    }

    if (mMuzFlash3rd != None && mMuzFlash3rd.Class != FlashClass)
    {
        mMuzFlash3rd.Destroy();
        mMuzFlash3rd = None;
    }

    if (mMuzFlash3rd == None)
    {
        mMuzFlash3rd = Spawn(FlashClass);

        if (mMuzFlash3rd == None)
            return;

        AttachToBone(mMuzFlash3rd, 'tip');

        if (mMuzFlashScale != 1.0 && BallisticEmitter(mMuzFlash3rd) != None)
            BallisticEmitter(mMuzFlash3rd).ScaleEmitter(mMuzFlash3rd, mMuzFlashScale);
    }

    mMuzFlash3rd.SpawnParticle(1);
}


//=============================================================================
// THIRD-PERSON MUZZLE POSITION
//=============================================================================

simulated function vector GetTracerStart()
{
    return GetBoneCoords('tip').Origin;
}


//=============================================================================
// QUEUE FLAME HIT
//=============================================================================

simulated function QueueFlameHit(vector Loc, vector Norm)
{
    local float HitTime;

    if (Instigator == None)
        return;

    HitTime = Level.TimeSeconds + VSize(Instigator.Location - Loc) / 3600;

    if (FlameHitFX == None)
        FlameHitFX = Spawn(class'BW_WD002_KF.Weapon_RSDarkStar_FireHit',,, Loc, Rotator(Norm));

    if (FlameHitFX != None)
        FlameHitFX.AddHit(Loc, Norm, HitTime);
}


//=============================================================================
// END FLAME HIT
//=============================================================================

simulated function EndFlameHit()
{
    if (FlameHitFX != None)
    {
        FlameHitFX.Kill();
        FlameHitFX = None;
    }
}


//=============================================================================
// FLAME SPRAY
//=============================================================================

simulated function InstantFireEffects(byte Mode)
{
    local vector TipLocation;
    local rotator AimRotation;
    local Weapon_RSDarkStar_Main DarkWeapon;
    local PlayerController PC;

    if (Mode != 1 || Level.NetMode == NM_DedicatedServer || Instigator == None)
        return;

    DarkWeapon = Weapon_RSDarkStar_Main(Instigator.Weapon);

    if (DarkWeapon == None)
        return;

    SprayLastUpdateTime = Level.TimeSeconds;

    TipLocation = GetTracerStart();
    AimRotation = Instigator.GetViewRotation();

    if (Flame == None)
        Flame = Spawn(class'Weapon_RSDarkStar_Spray', Instigator,, TipLocation, AimRotation);

    if (Flame != None)
    {
        PC = PlayerController(Instigator.Controller);

        Flame.bHidden = false;

        // Hide the world-space flame only in first person.
        if (Instigator.IsLocallyControlled() && !DarkWeapon.bBWThirdPersonCamera)
        {
            if (PC == None || !PC.bBehindView)
                Flame.bHidden = true;
        }

        Flame.SetLocation(TipLocation);
        Flame.SetRotation(AimRotation);
        Flame.SetFlameRange(VSize(mHitLocation - Flame.Location));
    }
}

simulated function StopSpray()
{
    if (Flame != None)
    {
        Flame.Kill();
        Flame.bHidden = false;
        Flame = None;
    }
}


//=============================================================================
// TICK
//=============================================================================

simulated event Tick(float DT)
{
    Super.Tick(DT);

    // Existing spray timeout.
    if (Flame != None && Level.TimeSeconds - SprayLastUpdateTime > 0.30)
        StopSpray();
}


//=============================================================================
// THIRD PERSON EFFECTS
//=============================================================================

simulated event ThirdPersonEffects()
{
    Super.ThirdPersonEffects();

    if (FlashCount > 0)
    {
        InstantFireEffects(FiringMode);
    }
    else
    {
        // Stop and remove the third-person muzzle flash.
        if (mMuzFlash3rd != None)
        {
            mMuzFlash3rd.Kill();
            mMuzFlash3rd = None;
        }

        // Stop any remaining flame spray.
        StopSpray();
    }
}


//=============================================================================
// CLEANUP
//=============================================================================

simulated event Destroyed()
{
    EndFlameHit();
    StopSpray();

    Super.Destroyed();
}


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    Mesh=SkeletalMesh'BWKF_WD002_RSDS_A.DarkStar_TP_Mesh'
    DrawScale=0.300000

    mMuzFlashClass=Class'BW_WD002_KF.Weapon_RSDarkStar_FlashEmitterSlow'
    mMuzFlashScale=0.300000

    mTracerClass=None
    mShellCaseEmitterClass=None
    SplashEffect=None

    LightType=LT_Pulse
    LightRadius=0.000000
    CullDistance=5000.000000

    MovementAnims(0)=JogF_Flamethrower
    MovementAnims(1)=JogB_Flamethrower
    MovementAnims(2)=JogL_Flamethrower
    MovementAnims(3)=JogR_Flamethrower

    CrouchAnims(0)=CHwalkF_Flamethrower
    CrouchAnims(1)=CHwalkB_Flamethrower
    CrouchAnims(2)=CHwalkL_Flamethrower
    CrouchAnims(3)=CHwalkR_Flamethrower

    WalkAnims(0)=WalkF_Flamethrower
    WalkAnims(1)=WalkB_Flamethrower
    WalkAnims(2)=WalkL_Flamethrower
    WalkAnims(3)=WalkR_Flamethrower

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

    TurnRightAnim=TurnR_Flamethrower
    TurnLeftAnim=TurnL_Flamethrower
    CrouchTurnRightAnim=CH_TurnR_Flamethrower
    CrouchTurnLeftAnim=CH_TurnL_Flamethrower

    IdleRestAnim=Idle_Flamethrower
    IdleCrouchAnim=CHIdle_Flamethrower
    IdleSwimAnim=Swim_Tread
    IdleWeaponAnim=Idle_Flamethrower
    IdleHeavyAnim=Idle_Flamethrower
    IdleRifleAnim=Idle_Flamethrower
    IdleChatAnim=Idle_Flamethrower

    FireAnims(0)=Fire_Flamethrower
    FireAnims(1)=Fire_Flamethrower
    FireAnims(2)=Fire_Flamethrower
    FireAnims(3)=Fire_Flamethrower

    FireAltAnims(0)=Fire_Flamethrower
    FireAltAnims(1)=Fire_Flamethrower
    FireAltAnims(2)=Fire_Flamethrower
    FireAltAnims(3)=Fire_Flamethrower

    FireCrouchAnims(0)=CHFire_Flamethrower
    FireCrouchAnims(1)=CHFire_Flamethrower
    FireCrouchAnims(2)=CHFire_Flamethrower
    FireCrouchAnims(3)=CHFire_Flamethrower

    FireCrouchAltAnims(0)=CHFire_Flamethrower
    FireCrouchAltAnims(1)=CHFire_Flamethrower
    FireCrouchAltAnims(2)=CHFire_Flamethrower
    FireCrouchAltAnims(3)=CHFire_Flamethrower

    HitAnims(0)=HitF_Flamethrower
    HitAnims(1)=HitB_Flamethrower
    HitAnims(2)=HitL_Flamethrower
    HitAnims(3)=HitR_Flamethrower

    PostFireBlendStandAnim=Blend_Flamethrower
    PostFireBlendCrouchAnim=CHBlend_Flamethrower
}