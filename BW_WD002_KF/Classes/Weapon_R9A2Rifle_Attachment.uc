class Weapon_R9A2Rifle_Attachment extends BallisticAttachment;

var() class<BCTraceEmitter> R9StandardTracerClass;
var() class<BCTraceEmitter> R9LaserTracerClass;
var() class<BCImpactManager> R9LaserImpactManagerClass;


simulated function PostBeginPlay()
{
    Super.PostBeginPlay();

    if (Instigator != None && Instigator.IsLocallyControlled())
        SetBoneScale(0, 0.0, 'Optics');
}

simulated function UpdateR9Visuals()
{
    local Weapon_R9A2Rifle_Main R9;
    local class<Emitter> NewFlashClass;
    local class<BCTraceEmitter> NewTracerClass;

    if (Instigator == None)
        return;

    R9 = Weapon_R9A2Rifle_Main(Instigator.Weapon);

    if (R9 == None)
        return;

    // Select the correct muzzle flash and tracer.
    if (R9.CurrentWeaponMode == 0)
    {
        NewFlashClass = class'BW_Core_KF.IceDartMuzzleFlash';
        NewTracerClass = None;
    }
    else if (R9.CurrentWeaponMode == 1)
    {
        NewFlashClass = class'BW_WD002_KF.Weapon_R9A2Rifle_FlashEmitter';
        NewTracerClass = R9LaserTracerClass;
    }
    else
    {
        NewFlashClass = class'BW_WD002_KF.Weapon_R9A2Rifle_FlashEmitter';
        NewTracerClass = R9StandardTracerClass;
    }

    // Replace the muzzle flash when required.
    if (mMuzFlashClass != NewFlashClass)
    {
        if (mMuzFlash3rd != None)
        {
            mMuzFlash3rd.Destroy();
            mMuzFlash3rd = None;
        }

        mMuzFlashClass = NewFlashClass;
    }

    // Update the tracer independently.
    mTracerClass = NewTracerClass;
}

simulated function ProcessThirdPersonHitEffects(optional BallisticAttachment TracerAttachment)
{
    local PlayerController PC;
    local BallisticWeapon BW;
    local BallisticInstantFire BIF;
    local Weapon_R9A2Rifle_Main R9;
    local Actor SurfaceActor;
    local Material HitMat;
    local vector SurfaceHitLocation, SurfaceHitNormal;
    local bool bLaserWorldImpact;

    if (Level.NetMode == NM_DedicatedServer)
        return;

    if (FiringMode == 0 || FiringMode == 1)
    {
        if (OldSpawnHitCount != SpawnHitCount)
        {
            OldSpawnHitCount = SpawnHitCount;
            GetHitInfo();

            PC = Level.GetLocalPlayerController();

            if (PC != None && (((Instigator != None) && (Instigator.Controller == PC)) || (PC.ViewTarget != None && VSize(PC.ViewTarget.Location - mHitLocation) < 4000)))
            {
                bLaserWorldImpact = false;

                R9 = None;
                if (Instigator != None)
                    R9 = Weapon_R9A2Rifle_Main(Instigator.Weapon);

                // LASER MODE: Spawn the surface-specific impact manager.
                if (R9 != None
                    && R9.CurrentWeaponMode == 1
                    && mHitActor != None
                    && mHitActor.bWorldGeometry
                    && R9LaserImpactManagerClass != None)
                {
                    // Follow the same material-trace approach used by BCImpactManager.
                    SurfaceActor = Trace(
                        SurfaceHitLocation,
                        SurfaceHitNormal,
                        mHitLocation - mHitNormal * 5.0,
                        mHitLocation,
                        false,
                        ,
                        HitMat
                    );

                    if (SurfaceActor != None
                        && SurfaceActor.bWorldGeometry
                        && HitMat != None)
                    {
                        R9LaserImpactManagerClass.static.StartSpawn(
                            mHitLocation,
                            mHitNormal,
                            HitMat.SurfaceType,
                            self
                        );

                        bLaserWorldImpact = true;
                    }
                }

                // Preserve the normal hit effect for everything except
                // Laser-mode world impacts handled by BCImpactManager.
                if (mHitActor != None
                    && BallisticHitEffectClass != None
                    && !bLaserWorldImpact)
                {
                    Spawn(BallisticHitEffectClass,,, mHitLocation, Rotator(-mHitNormal));
                }

                CheckForSplash();

                // First-person tracer for locally controlled players.
                if (Instigator != None && Instigator.IsLocallyControlled() && Instigator.IsFirstPerson())
                {
                    BW = BallisticWeapon(Instigator.Weapon);

                    if (BW != None)
                    {
                        BIF = BW.GetBallisticFireMode(FiringMode);

                        if (BIF != None)
                            BIF.SpawnFirstPersonTracer(mHitLocation);
                    }
                }
                // Otherwise, use the selected third-person attachment.
                else if (TracerAttachment != None)
                {
                    TracerAttachment.mHitLocation = mHitLocation;
                    TracerAttachment.SpawnTracer();
                }
                else
                    SpawnTracer();
            }
        }
    }
}


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    Mesh=SkeletalMesh'BWKF_WD002_R9A1_A.R9A1_TP_Mesh'
	DrawScale=0.200000

    mMuzFlashClass=Class'BW_WD002_KF.Weapon_R9A1Rifle_FlashEmitter'
    mMuzFlashScale=0.200000

	R9StandardTracerClass=Class'BW_WD002_KF.Weapon_R9A1Rifle_TraceEmitter'
	R9LaserTracerClass=Class'BW_WD002_KF.Weapon_R9A1Rifle_TraceEmitterLaser'
	R9LaserImpactManagerClass=Class'BW_WD002_KF.Weapon_R9A1Rifle_ImpactManagerLaser'

    mTracerClass=Class'BW_WD002_KF.Weapon_R9A1Rifle_TraceEmitter'
    mShellCaseEmitterClass=Class'BW_WD002_KF.Weapon_R9A1Rifle_Brass'
    SplashEffect=Class'BulletSplashEmitter'

    LightType=LT_Pulse
    LightRadius=0.000000
    CullDistance=5000.000000

    //=======================================================================
    // THIRD PERSON ANIMATIONS
    //=======================================================================

    MovementAnims(0)=JogF_M14
    MovementAnims(1)=JogB_M14
    MovementAnims(2)=JogL_M14
    MovementAnims(3)=JogR_M14
    CrouchAnims(0)=CHwalkF_M14
    CrouchAnims(1)=CHwalkB_M14
    CrouchAnims(2)=CHwalkL_M14
    CrouchAnims(3)=CHwalkR_M14
    WalkAnims(0)=WalkF_M14
    WalkAnims(1)=WalkB_M14
    WalkAnims(2)=WalkL_M14
    WalkAnims(3)=WalkR_M14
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

    TurnRightAnim=TurnR_M14
    TurnLeftAnim=TurnL_M14
    CrouchTurnRightAnim=CH_TurnR_M14
    CrouchTurnLeftAnim=CH_TurnL_M14
    IdleRestAnim=Idle_M14//Idle_Rest
    IdleCrouchAnim=CHIdle_M14
    IdleSwimAnim=Swim_Tread
    IdleWeaponAnim=Idle_M14//Idle_Rifle
    IdleHeavyAnim=Idle_M14//Idle_Biggun
    IdleRifleAnim=Idle_M14//Idle_Rifle
    IdleChatAnim=Idle_M14
    FireAnims(0)=Fire_M14
    FireAnims(1)=Fire_M14
    FireAnims(2)=Fire_M14
    FireAnims(3)=Fire_M14
    FireAltAnims(0)=Fire_M14
    FireAltAnims(1)=Fire_M14
    FireAltAnims(2)=Fire_M14
    FireAltAnims(3)=Fire_M14
    FireCrouchAnims(0)=CHFire_M14
    FireCrouchAnims(1)=CHFire_M14
    FireCrouchAnims(2)=CHFire_M14
    FireCrouchAnims(3)=CHFire_M14
    FireCrouchAltAnims(0)=CHFire_M14
    FireCrouchAltAnims(1)=CHFire_M14
    FireCrouchAltAnims(2)=CHFire_M14
    FireCrouchAltAnims(3)=CHFire_M14
    HitAnims(0)=HitF_M14
    HitAnims(1)=HitB_M14
    HitAnims(2)=HitL_M14
    HitAnims(3)=HitR_M14
    PostFireBlendStandAnim=Blend_M14
    PostFireBlendCrouchAnim=CHBlend_M14
	Skins(1)=Shader'BWKF_WD002_R9A1_T.R9A1.USSR-Shiny'
}