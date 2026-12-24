class Weapon_MarlinEliteRifle_Attachment extends BallisticAttachment;

var() class<BCTraceEmitter> GaussTracerClass;
var() class<BCImpactManager> GaussImpactManager;

var Weapon_MarlinEliteRifle_ChargeEffect GaussEffects[8];
var int GaussEffectCount;

var bool bGauss;

replication
{
    reliable if (Role == ROLE_Authority)
        bGauss, GaussEffectCount;
}

simulated function PostNetReceive()
{
    Super.PostNetReceive();

    UpdateGaussEffects();
}

simulated function SetGaussEffectCount(int NewCount)
{
    GaussEffectCount = NewCount;
    UpdateGaussEffects();
}

simulated function UpdateGaussEffects()
{
    local int i;
    local name BoneName;

    if (Level.NetMode == NM_DedicatedServer)
        return;

    GaussEffectCount = Clamp(GaussEffectCount, 0, 8);

    for (i = 0; i < 8; i++)
    {
        if (i < GaussEffectCount)
        {
            if (GaussEffects[i] == None)
            {
                switch (i)
                {
                    case 0: BoneName = 'GaussCharge1'; break;
                    case 1: BoneName = 'GaussCharge2'; break;
                    case 2: BoneName = 'GaussCharge3'; break;
                    case 3: BoneName = 'GaussCharge4'; break;
                    case 4: BoneName = 'GaussCharge5'; break;
                    case 5: BoneName = 'GaussCharge6'; break;
                    case 6: BoneName = 'GaussCharge7'; break;
                    case 7: BoneName = 'GaussCharge8'; break;
                }

                GaussEffects[i] = Spawn(class'Weapon_MarlinEliteRifle_ChargeEffect',,, Location);

                if (GaussEffects[i] != None)
                {
                    class'BallisticEmitter'.static.ScaleEmitter(GaussEffects[i], 0.3);
                    AttachToBone(GaussEffects[i], BoneName);
                }
            }
        }
        else if (GaussEffects[i] != None)
        {
            GaussEffects[i].Destroy();
            GaussEffects[i] = None;
        }
    }
}

simulated event Destroyed()
{
    local int i;

    for (i = 0; i < 8; i++)
    {
        if (GaussEffects[i] != None)
        {
            GaussEffects[i].Destroy();
            GaussEffects[i] = None;
        }
    }

    GaussEffectCount = 0;

    Super.Destroyed();
}

simulated function SpawnTracer()
{
    local BCTraceEmitter Tracer;
    local vector SpawnLoc;
    local float Dist;
    local class<Emitter> SelectedTracerClass;

    if (!bDoFiringEffects)
        return;

    SpawnLoc = GetTracerStart();
    Dist = VSize(mHitLocation - SpawnLoc);

    if (bGauss)
        SelectedTracerClass = GaussTracerClass;
    else
        SelectedTracerClass = mTracerClass;

    if (Dist > mTracerMinDistance && SelectedTracerClass != None)
    {
        Tracer = BCTraceEmitter(Spawn(SelectedTracerClass, self,, SpawnLoc, Rotator(mHitLocation - SpawnLoc)));

        if (Tracer != None)
            Tracer.Initialize(Dist);
    }
}

simulated event ThirdPersonEffects()
{
    local PlayerController PC;

    if (Level.NetMode == NM_DedicatedServer)
        return;

    if (FiringMode == 0 || FiringMode == 1)
    {
        if (OldSpawnHitCount != SpawnHitCount)
        {
            OldSpawnHitCount = SpawnHitCount;
            GetHitInfo();

            PC = Level.GetLocalPlayerController();

            if (((Instigator != None) && (Instigator.Controller == PC)) || (PC != None && PC.ViewTarget != None && VSize(PC.ViewTarget.Location - mHitLocation) < 4000))
            {
                if (mHitActor != None)
                {
                    if (bGauss && GaussImpactManager != None)
                        GaussImpactManager.static.StartSpawn(mHitLocation, mHitNormal, int(mHitActor.SurfaceType), Instigator);
                    else if (BallisticHitEffectClass != None)
                        Spawn(BallisticHitEffectClass,,, mHitLocation, Rotator(-mHitNormal));
                }

                CheckForSplash();
                SpawnTracer();
            }
        }
    }

    if (FlashCount > 0)
    {
        if (KFPawn(Instigator) != None)
        {
            if (FiringMode == 0)
                KFPawn(Instigator).StartFiringX(false, bRapidFire);
            else
                KFPawn(Instigator).StartFiringX(true, bRapidFire);
        }

        if (bDoFiringEffects)
        {
            PC = Level.GetLocalPlayerController();

            if ((Level.TimeSeconds - LastRenderTime > 0.2) && (Instigator.Controller != PC))
                return;

            WeaponLight();
            DoFlashEmitter();
            EjectBrass();
        }
    }
    else
    {
        GotoState('');
    }
}


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    Mesh=SkeletalMesh'BWKF_WD002_Marlin_A.Marlin_TP_Mesh'
	DrawScale=1.000000

    mMuzFlashClass=Class'BW_WD002_KF.Weapon_MarlinEliteRifle_FlashEmitter'
    mMuzFlashScale=0.400000

    mTracerClass=Class'BW_WD002_KF.Weapon_MarlinEliteRifle_TraceEmitter'
    mShellCaseEmitterClass=Class'BW_WD002_KF.Weapon_MarlinEliteRifle_Brass'
    SplashEffect=Class'BulletSplashEmitter'

    LightType=LT_Pulse
    LightRadius=0.000000
    CullDistance=5000.000000
	
	GaussTracerClass=Class'BW_WD002_KF.Weapon_MarlinEliteRifle_GaussTraceEmitter'
	GaussImpactManager=Class'BW_WD002_KF.Weapon_MarlinEliteRifle_GaussImpactManager'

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