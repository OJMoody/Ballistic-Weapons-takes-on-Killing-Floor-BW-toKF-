class Weapon_GRS9Pistol_Attachment extends BallisticAttachment;

var() class<BCImpactManager> LaserImpactManagerClass;
var() class<Emitter> LaserFlashEmitterClass;
var Emitter LaserFlashEmitter;

var byte GRS9LaserFlashCount;
var byte GRS9LastLaserFlashCount;

var() class<Actor> GRS9LaserActorClass;
var() float GRS9LaserRange;
var() float GRS9LaserWidth;
var() float GRS9OverchargeLaserWidth;

var Actor GRS9LaserActor;
var bool bGRS9LaserActive;
var byte GRS9LaserMode;
var() float GRS9LaserFlashScale;


replication
{
	reliable if (Role == ROLE_Authority)
		GRS9LaserFlashCount, bGRS9LaserActive, GRS9LaserMode;
}

simulated function vector GetGRS9LaserOrigin()
{
	return GetBoneCoords('tip2').Origin;
}


//=============================================================================
// INITIALISE LASER FLASH
//=============================================================================

simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();

	InitGRS9LaserFlash();
}


//=============================================================================
// INITIALISE LASER FLASH EMITTER
//=============================================================================

simulated function InitGRS9LaserFlash()
{
	if (LaserFlashEmitter != None || LaserFlashEmitterClass == None)
		return;

	LaserFlashEmitter = Spawn(LaserFlashEmitterClass);

	if (LaserFlashEmitter != None)
	{
		class'BallisticEmitter'.static.ScaleEmitter(LaserFlashEmitter, DrawScale * GRS9LaserFlashScale);
		AttachToBone(LaserFlashEmitter, 'tip2');
	}
}


//=============================================================================
// SET LASER STATE
//=============================================================================

simulated function SetGRS9LaserState(bool bActive, byte Mode)
{
	log("GRS9 TP: SetGRS9LaserState RECEIVED Active=" $ bActive $ " Mode=" $ Mode);

	bGRS9LaserActive = bActive;
	GRS9LaserMode = Mode;

	if (!bActive)
		DestroyGRS9LaserActor();
}


//=============================================================================
// UPDATE THIRD-PERSON LASER
//=============================================================================

simulated event Tick(float DeltaTime)
{
	UpdateGRS9Laser();
}


//=============================================================================
// UPDATE THIRD-PERSON LASER ACTOR
//=============================================================================

simulated function UpdateGRS9Laser()
{
	local vector LaserStart, LaserEnd;
	local vector HitLocation, HitNormal;
	local vector LaserScale;
	local rotator LaserRotation;
	local Actor HitActor;
	local float LaserLength, LaserWidth;
	local BallisticWeapon BW;

	if (!bGRS9LaserActive || Instigator == None)
	{
		DestroyGRS9LaserActor();
		return;
	}

	if (Level.NetMode == NM_DedicatedServer)
		return;

	BW = BallisticWeapon(Instigator.Weapon);

	if (Instigator.IsLocallyControlled() && Instigator.IsFirstPerson() && (BW == None || !BW.bBWThirdPersonCamera))
	{
		DestroyGRS9LaserActor();
		return;
	}

	if (GRS9LaserActorClass == None)
		return;

	if (GRS9LaserActor == None)
		GRS9LaserActor = Spawn(GRS9LaserActorClass, self);

	if (GRS9LaserActor == None)
		return;

	GRS9LaserActor.bHidden = False;

	// The laser always originates from the third-person muzzle.
	LaserStart = GetGRS9LaserOrigin();

	// Use the custom camera's centre-screen aim point for the local player.
	if (Instigator.IsLocallyControlled() && BW != None && BW.bBWThirdPersonCamera)
	{
		if (BW.bBWThirdPersonAimPointValid)
		{
			LaserEnd.X = BW.BWThirdPersonAimPoint.X;
			LaserEnd.Y = BW.BWThirdPersonAimPoint.Y;
			LaserEnd.Z = BW.BWThirdPersonAimPoint.Z;
		}
		else
			LaserEnd = LaserStart + vector(Instigator.GetViewRotation()) * GRS9LaserRange;
	}
	else
	{
		// Remote players retain the existing view-direction behaviour.
		LaserEnd = LaserStart + vector(Instigator.GetViewRotation()) * GRS9LaserRange;
	}

	// Trace from the muzzle to the camera's aim point.
	// This accounts for obstructions between the muzzle and the target.
	HitActor = Trace(HitLocation, HitNormal, LaserEnd, LaserStart, true);

	if (HitActor != None)
		LaserEnd = HitLocation;

	LaserLength = VSize(LaserEnd - LaserStart);

	if (LaserLength < 1.0)
		return;

	if (GRS9LaserMode == 2)
		LaserWidth = GRS9OverchargeLaserWidth;
	else
		LaserWidth = GRS9LaserWidth;

	LaserRotation = Rotator(LaserEnd - LaserStart);

	LaserScale.X = LaserLength / 128;
	LaserScale.Y = LaserWidth;
	LaserScale.Z = LaserWidth;

	GRS9LaserActor.SetLocation(LaserStart);
	GRS9LaserActor.SetRotation(LaserRotation);
	GRS9LaserActor.SetDrawScale3D(LaserScale);
}


//=============================================================================
// DESTROY THIRD-PERSON LASER ACTOR
//=============================================================================

simulated function DestroyGRS9LaserActor()
{
	if (GRS9LaserActor != None)
	{
		GRS9LaserActor.Destroy();
		GRS9LaserActor = None;
	}
}


//=============================================================================
// TRIGGER LASER FLASH
//=============================================================================

simulated function TriggerGRS9LaserFlash()
{
	if (Role == ROLE_Authority)
		GRS9LaserFlashCount++;

	PlayGRS9LaserFlash();
}


//=============================================================================
// PLAY LASER FLASH
//=============================================================================

simulated function PlayGRS9LaserFlash()
{
	if (LaserFlashEmitter == None)
		InitGRS9LaserFlash();

	if (LaserFlashEmitter != None)
		LaserFlashEmitter.Trigger(self, Instigator);
}


//=============================================================================
// REPLICATED LASER FLASH
//=============================================================================

simulated function PostNetReceive()
{
	Super.PostNetReceive();

	if (GRS9LaserFlashCount != GRS9LastLaserFlashCount)
	{
		GRS9LastLaserFlashCount = GRS9LaserFlashCount;
		PlayGRS9LaserFlash();
	}
}


//=============================================================================
// CLEANUP
//=============================================================================

simulated function Destroyed()
{
	if (LaserFlashEmitter != None)
	{
		LaserFlashEmitter.Destroy();
		LaserFlashEmitter = None;
	}
	
	DestroyGRS9LaserActor();

	Super.Destroyed();
}


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    GRS9LaserActorClass=Class'BW_WD004_KF.Weapon_GRS9Pistol_LaserActor'
	GRS9LaserRange=10000.000000
	GRS9LaserWidth=2.000000
	GRS9OverchargeLaserWidth=5.000000
	GRS9LaserFlashScale=0.150000
	
	Mesh=SkeletalMesh'BWKF_GRS9_A.GRS9_TP_Mesh'
	DrawScale=1.200000

    mMuzFlashClass=Class'BW_WD004_KF.Weapon_GRS9Pistol_FlashEmitter'
    mMuzFlashScale=0.200000
	
	LaserFlashEmitterClass=Class'BW_WD004_KF.Weapon_GRS9Pistol_LaserFlashEmitter'
	LaserImpactManagerClass=Class'BW_WD004_KF.Weapon_GRS9Pistol_LaserImpactManager'

    mTracerClass=Class'BW_WD004_KF.Weapon_GRS9Pistol_TraceEmitter'
    mShellCaseEmitterClass=Class'BW_WD004_KF.Weapon_GRS9Pistol_Brass'
    SplashEffect=Class'BulletSplashEmitter'

    LightType=LT_Pulse
    LightRadius=0.000000
    CullDistance=5000.000000

    //=======================================================================
    // THIRD PERSON ANIMATIONS
    //=======================================================================

    MovementAnims(0)=JogF_Single9mm
    MovementAnims(1)=JogB_Single9mm
    MovementAnims(2)=JogL_Single9mm
    MovementAnims(3)=JogR_Single9mm
    CrouchAnims(0)=CHwalkF_Single9mm
    CrouchAnims(1)=CHwalkB_Single9mm
    CrouchAnims(2)=CHwalkL_Single9mm
    CrouchAnims(3)=CHwalkR_Single9mm
    WalkAnims(0)=WalkF_Single9mm
    WalkAnims(1)=WalkB_Single9mm
    WalkAnims(2)=WalkL_Single9mm
    WalkAnims(3)=WalkR_Single9mm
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
    TurnRightAnim=TurnR_Single9mm
    TurnLeftAnim=TurnL_Single9mm
    CrouchTurnRightAnim=CH_TurnR_Single9mm
    CrouchTurnLeftAnim=CH_TurnL_Single9mm
    IdleRestAnim=Idle_Single9mm
    IdleCrouchAnim=CHIdle_Single9mm
    IdleSwimAnim=Swim_Tread
    IdleWeaponAnim=Idle_Single9mm
    IdleHeavyAnim=Idle_Single9mm
    IdleRifleAnim=Idle_Single9mm
    IdleChatAnim=Idle_Single9mm
    FireAnims(0)=Fire_Single9mm
    FireAnims(1)=Fire_Single9mm
    FireAnims(2)=Fire_Single9mm
    FireAnims(3)=Fire_Single9mm
    FireAltAnims(0)=Fire_Single9mm
    FireAltAnims(1)=Fire_Single9mm
    FireAltAnims(2)=Fire_Single9mm
    FireAltAnims(3)=Fire_Single9mm
    FireCrouchAnims(0)=CHFire_Single9mm
    FireCrouchAnims(1)=CHFire_Single9mm
    FireCrouchAnims(2)=CHFire_Single9mm
    FireCrouchAnims(3)=CHFire_Single9mm
    FireCrouchAltAnims(0)=CHFire_Single9mm
    FireCrouchAltAnims(1)=CHFire_Single9mm
    FireCrouchAltAnims(2)=CHFire_Single9mm
    FireCrouchAltAnims(3)=CHFire_Single9mm
    HitAnims(0)=HitF_Single9mm
    HitAnims(1)=HitB_Single9mm
    HitAnims(2)=HitL_Single9mm
    HitAnims(3)=HitR_Single9mm
    PostFireBlendStandAnim=Blend_Single9mm
    PostFireBlendCrouchAnim=CHBlend_Single9mm
}