class Weapon_MarlinDualRifle_Attachment extends BallisticAttachment;

var() name HiddenBones[2];
var Weapon_MarlinDualRifle_Main myWeap;


//=============================================================================
// INITIALIZATION
//=============================================================================

function InitFor(Inventory I)
{
    Super.InitFor(I);

    if (Weapon_MarlinDualRifle_Main(I) != None)
        myWeap = Weapon_MarlinDualRifle_Main(I);
}

simulated function PostBeginPlay()
{
    local int i;

    Super.PostBeginPlay();

    if (Instigator != None && Instigator.IsLocallyControlled())
    {
        for (i = 0; i < ArrayCount(HiddenBones); i++)
        {
            if (HiddenBones[i] != '')
                SetBoneScale(i, 0.0, HiddenBones[i]);
        }
    }
}


//=============================================================================
// THIRD PERSON EFFECTS
//=============================================================================

simulated function ThirdPersonEffects()
{
    local BallisticAttachment AltAttachment;

    if (myWeap != None)
    {
        if (myWeap.WasLastDualFireLeft())
        {
            if (myWeap.AltThirdPersonActor != None)
                AltAttachment = BallisticAttachment(myWeap.AltThirdPersonActor);

            // Process hit effects using the primary attachment,
            // but spawn the tracer from the off-hand attachment.
            ProcessThirdPersonHitEffects(AltAttachment);

            if (FlashCount <= 0)
                return;

            if (KFPawn(Instigator) != None)
                KFPawn(Instigator).StartFiringX(true, bRapidFire);

            if (bDoFiringEffects && AltAttachment != None)
            {
                AltAttachment.WeaponLight();
                AltAttachment.DoFlashEmitter();

                if ((AltAttachment.mShellCaseEmitter == None) && (Level.DetailMode != DM_Low) && !Level.bDropDetail)
                {
                    AltAttachment.mShellCaseEmitter = AltAttachment.Spawn(AltAttachment.mShellCaseEmitterClass);

                    if (AltAttachment.mShellCaseEmitter != None)
                        AltAttachment.AttachToBone(AltAttachment.mShellCaseEmitter, AltAttachment.ShellEjectBoneName);
                }

                if (AltAttachment.mShellCaseEmitter != None)
                    AltAttachment.mShellCaseEmitter.mStartParticles++;
            }

            return;
        }

        if (bIsOffHand)
            return;
    }

    Super.ThirdPersonEffects();
}

simulated function vector GetTracerStart()
{
    local Pawn P;

    P = Pawn(Owner);

    if ((P != None) && P.IsFirstPerson() && P.Weapon != None)
        return P.Weapon.GetEffectStart();

    if (Instigator != None && (Level.TimeSeconds - LastRenderTime) > 2)
        return Instigator.Location;

    if (bIsOffHand)
        return GetBoneCoords(LeftTracerBone).Origin;

    return GetBoneCoords(RightTracerBone).Origin;
}


//=============================================================================
// DUAL MESH SETUP
//=============================================================================

simulated function SetDualMesh(bool bOffHand)
{
    bIsOffHand = bOffHand;
}


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    Mesh=SkeletalMesh'BWKF_WD002_Marlin_A.Marlin_TP_Mesh'
    DrawScale=1.000000

    mMuzFlashClass=Class'BW_WD002_KF.Weapon_MarlinDualRifle_FlashEmitter'
    mMuzFlashScale=0.400000

    mTracerClass=Class'BW_WD002_KF.Weapon_MarlinDualRifle_TraceEmitter'
    mShellCaseEmitterClass=Class'BW_WD002_KF.Weapon_MarlinDualRifle_Brass'
    SplashEffect=Class'BulletSplashEmitter'

    LightType=LT_Pulse
    LightRadius=0.000000
    CullDistance=5000.000000

    //=======================================================================
    // THIRD PERSON ANIMATIONS
    //=======================================================================

    MovementAnims(0)=JogF_Dual9mm
    MovementAnims(1)=JogB_Dual9mm
    MovementAnims(2)=JogL_Dual9mm
    MovementAnims(3)=JogR_Dual9mm
    CrouchAnims(0)=CHwalkF_Dual9mm
    CrouchAnims(1)=CHwalkB_Dual9mm
    CrouchAnims(2)=CHwalkL_Dual9mm
    CrouchAnims(3)=CHwalkR_Dual9mm
    WalkAnims(0)=WalkF_Dual9mm
    WalkAnims(1)=WalkB_Dual9mm
    WalkAnims(2)=WalkL_Dual9mm
    WalkAnims(3)=WalkR_Dual9mm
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

    TurnRightAnim=TurnR_Dual9mm
    TurnLeftAnim=TurnL_Dual9mm
    CrouchTurnRightAnim=CH_TurnR_Dual9mm
    CrouchTurnLeftAnim=CH_TurnL_Dual9mm
    IdleRestAnim=Idle_Dual9mm
    IdleCrouchAnim=CHIdle_Dual9mm
    IdleSwimAnim=Swim_Tread
    IdleWeaponAnim=Idle_Dual9mm
    IdleHeavyAnim=Idle_Dual9mm
    IdleRifleAnim=Idle_Dual9mm
    IdleChatAnim=Idle_Dual9mm

    FireAnims(0)=DualiesAttackRight
    FireAnims(1)=DualiesAttackRight
    FireAnims(2)=DualiesAttackRight
    FireAnims(3)=DualiesAttackRight
    FireAltAnims(0)=DualiesAttackLeft
    FireAltAnims(1)=DualiesAttackLeft
    FireAltAnims(2)=DualiesAttackLeft
    FireAltAnims(3)=DualiesAttackLeft
    FireCrouchAnims(0)=CHDualiesAttackRight
    FireCrouchAnims(1)=CHDualiesAttackRight
    FireCrouchAnims(2)=CHDualiesAttackRight
    FireCrouchAnims(3)=CHDualiesAttackRight
    FireCrouchAltAnims(0)=CHDualiesAttackLeft
    FireCrouchAltAnims(1)=CHDualiesAttackLeft
    FireCrouchAltAnims(2)=CHDualiesAttackLeft
    FireCrouchAltAnims(3)=CHDualiesAttackLeft

    HitAnims(0)=HitF_Dual9mmm
    HitAnims(1)=HitB_Dual9mm
    HitAnims(2)=HitL_Dual9mm
    HitAnims(3)=HitR_Dual9mm

    PostFireBlendStandAnim=Blend_Dual9mm
    PostFireBlendCrouchAnim=CHBlend_Dual9mm

    HiddenBones(0)=Gauss
    HiddenBones(1)=Gauss_2
}