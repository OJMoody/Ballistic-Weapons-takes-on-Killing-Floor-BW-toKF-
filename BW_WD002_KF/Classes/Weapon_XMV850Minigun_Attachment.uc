class Weapon_XMV850Minigun_Attachment extends BallisticAttachment;

var Weapon_XMV850Minigun_BackPack XMVBackPack;

//=============================================================================
// BARREL ROTATION
//=============================================================================

var byte NetBarrelSpeed;
var float BarrelSpeed;
var int BarrelTurn;

replication
{
    unreliable if (Role == ROLE_Authority)
        NetBarrelSpeed;
}

simulated function DoFlashEmitter()
{
    if (mMuzFlash3rd == None)
    {
        if (mMuzFlashClass == None)
            return;

        mMuzFlash3rd = Spawn(mMuzFlashClass);

        if (mMuzFlash3rd == None)
            return;

        AttachToBone(mMuzFlash3rd, 'tip');

        // Rotate the third-person muzzle flash 90 degrees around Roll.
        mMuzFlash3rd.SetRelativeRotation(rot(-16384, 0, 0));

        if (mMuzFlashScale != 1.0 && BallisticEmitter(mMuzFlash3rd) != None)
            BallisticEmitter(mMuzFlash3rd).ScaleEmitter(mMuzFlash3rd, mMuzFlashScale);
    }

    if (mMuzFlash3rd != None)
        mMuzFlash3rd.SpawnParticle(1);
}

//=============================================================================
// TICK
//=============================================================================

simulated event Tick(float DT)
{
    local Rotator BT;

    super.Tick(DT);

    if (Role == ROLE_Authority)
        NetBarrelSpeed = byte(FClamp(BarrelSpeed, 0.0, 1.0) * 255);

    else
        BarrelSpeed = float(NetBarrelSpeed) / 255.0;

    if (Level.NetMode != NM_DedicatedServer && BarrelSpeed > 0)
    {
        BarrelTurn += BarrelSpeed * 655360 * DT;

        BT.Yaw = BarrelTurn;
        SetBoneRotation('Barrels', BT);
    }
}


//=============================================================================
// BACKPACK
//=============================================================================

function InitFor(Inventory I)
{
    Super.InitFor(I);

    SpawnXMVBackPack();
}

function SpawnXMVBackPack()
{
    if (Role != ROLE_Authority || Instigator == None || XMVBackPack != None)
        return;

    XMVBackPack = Spawn(class'Weapon_XMV850Minigun_BackPack', Instigator,, Instigator.Location, Instigator.Rotation);

    if (XMVBackPack != None)
    {
        if (!Instigator.AttachToBone(XMVBackPack, 'CHR_Ribcage'))
        {
            XMVBackPack.Destroy();
            XMVBackPack = None;
        }
        else
        {
            XMVBackPack.SetRelativeRotation(XMVBackPack.BackPackRotation);
            XMVBackPack.SetRelativeLocation(XMVBackPack.BackPackOffset);
        }
    }
}

simulated event Destroyed()
{
    if (Role == ROLE_Authority && XMVBackPack != None)
        XMVBackPack.Destroy();

    Super.Destroyed();
}


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    Mesh=SkeletalMesh'BWKF_WD002_XMV_A.XMV850_TP_Mesh'
	DrawScale=0.300000

    mMuzFlashClass=Class'BW_WD002_KF.Weapon_XMV850Minigun_FlashEmitter'
    mMuzFlashScale=0.400000

    mTracerClass=Class'BW_WD002_KF.Weapon_XMV850Minigun_TraceEmitter'
    mShellCaseEmitterClass=Class'BW_WD002_KF.Weapon_XMV850Minigun_Brass'
    SplashEffect=Class'BulletSplashEmitter'

    LightType=LT_Pulse
    LightRadius=0.000000
    CullDistance=5000.000000

    //=======================================================================
    // THIRD PERSON ANIMATIONS
    //=======================================================================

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
    IdleRestAnim=Idle_Flamethrower//Idle_Rest
    IdleCrouchAnim=CHIdle_Flamethrower
    IdleSwimAnim=Swim_Tread
    IdleWeaponAnim=Idle_Flamethrower//Idle_Rifle
    IdleHeavyAnim=Idle_Flamethrower//Idle_Biggun
    IdleRifleAnim=Idle_Flamethrower//Idle_Rifle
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