class Weapon_GRS9DualPistol_SecondaryFire extends BallisticInstantFire;


//=============================================================================
// GRS9 LASER CONFIGURATION
//=============================================================================

var() class<Actor> GRS9LaserActorClass;
var() name GRS9LaserBone;

var() float GRS9LaserRange;
var() float GRS9LaserWidth;
var() float GRS9OverchargeLaserWidth;

var() float GRS9QuickChargeTime;
var() float GRS9OverchargeTime;

var() float GRS9BatteryCapacity;
var() float GRS9MinimumBattery;
var() float GRS9QuickBatteryDrain;
var() float GRS9OverchargeBatteryDrain;
var() float GRS9BatteryRechargeRate;
var() float GRS9RechargeDelayTime;
var float GRS9HeatCooldownDuration;
var bool bGRS9HeatCooling;

var() float GRS9ImpactInterval;

var() Sound GRS9ChargeSound;
var() Sound GRS9LaserBurnSound;
var() Sound GRS9LaserFireSound;

var() float GRS9QuickDamagePerSecond;
var() float GRS9OverchargeDamagePerSecond;

var() float GRS9QuickImpactScale;
var() float GRS9OverchargeImpactScale;

var float GRS9DamageAccumulator;

var() class<Emitter> GRS9LaserFlashEmitterClass;
var float GRS9NextFlashTime;
var() float GRS9FlashInterval;


//=============================================================================
// GRS9 LASER RUNTIME STATE
//=============================================================================

var bool bGRS9LaserHeld;
var bool bGRS9LaserCharging;
var bool bGRS9LaserActive;
var bool bGRS9LaserReversing;

var float GRS9ReverseFrame;
var float GRS9ReverseDuration;

var float GRS9Heat;
var float GRS9ChargeDuration;

var float GRS9Battery;
var float GRS9RechargeDelay;

var float GRS9NextImpactTime;

var Actor GRS9LaserActor;


//=============================================================================
// FIRE
//=============================================================================

simulated function ModeDoFire()
{
	StartGRS9Laser();
}


//=============================================================================
// STOP FIRING
//=============================================================================

simulated function StopFiring()
{
	Super.StopFiring();

	StopGRS9Laser();
}


//=============================================================================
// TRIGGER LASER FLASH
//=============================================================================

simulated function TriggerGRS9LaserFlash()
{
	local Weapon_GRS9DualPistol_Attachment GRS9Attachment;
	local Emitter Flash;

	if (Weapon == None || !bGRS9LaserActive)
		return;

	// First-person flash.
	if (GRS9LaserFlashEmitterClass != None)
	{
		Flash = Weapon.Spawn(GRS9LaserFlashEmitterClass, Weapon);

		if (Flash != None)
		{
			class'BallisticEmitter'.static.ScaleEmitter(Flash, Weapon.DrawScale * 0.15);
			Weapon.AttachToBone(Flash, GRS9LaserBone);
			Flash.Trigger(Weapon, Instigator);
			Flash.LifeSpan = 0.5;
		}
	}

	// Third-person flash.
	GRS9Attachment = Weapon_GRS9DualPistol_Attachment(Weapon.ThirdPersonActor);

	if (GRS9Attachment != None)
		GRS9Attachment.TriggerGRS9LaserFlash();
}


//=============================================================================
// FIRE VALIDATION
//=============================================================================

simulated function bool AllowFire()
{
	local Weapon_GRS9DualPistol_Main GRS9;
	local KFPawn KFP;

	GRS9 = Weapon_GRS9DualPistol_Main(Weapon);
	KFP = KFPawn(Instigator);

	if (GRS9 == None || KFP == None)
		return false;

	if (GRS9.bIsReloading)
		return false;

	if (GRS9.IsHoldingMelee() || GRS9.IsActionLocked())
		return false;

	if (KFP.SecondaryItem != None || KFP.bThrowingNade)
		return false;

	if (!CanStartGRS9Laser())
		return false;

	if (bGRS9HeatCooling)
		return false;

	return true;
}


//=============================================================================
// ACTIVATE LASER
//=============================================================================

simulated function ActivateGRS9Laser()
{
	local Weapon_GRS9DualPistol_Main GRS9;

	GRS9 = Weapon_GRS9DualPistol_Main(Weapon);

	if (GRS9 == None || !bGRS9LaserHeld || !bGRS9LaserCharging)
		return;

	GRS9.AmbientSound = None;

	bGRS9LaserCharging = false;
	bGRS9LaserActive = true;
	GRS9Heat = 1.0;

	UpdateGRS9AttachmentLaser(true);

	GRS9.LoopAnim(GetGRS9LaserAnim(
		'LoopFire',
		'LoopFireOpen',
		'LoopFireOpenRight',
		'SightLoopFire',
		'SightLoopFireOpen',
		'SightLoopFireOpenRight'), 1.0, 0.0);

	GRS9.AmbientSound = GRS9LaserBurnSound;

	if (GRS9.CurrentWeaponMode == 2)
		GRS9.PlayOwnedSound(GRS9LaserFireSound, SLOT_Interact, 1.0,, 32);
}


//=============================================================================
// GRS9 LASER ANIMATION SELECTION
//=============================================================================

simulated function name GetGRS9LaserAnim(
	name NormalAnim,
	name OpenAnim,
	name OpenRightAnim,
	name SightNormalAnim,
	name SightOpenAnim,
	name SightOpenRightAnim)
{
	local Weapon_GRS9DualPistol_Main GRS9;

	GRS9 = Weapon_GRS9DualPistol_Main(Weapon);

	if (GRS9 == None)
		return NormalAnim;

	if (GRS9.MagAmmoRemaining <= 0)
	{
		if (GRS9.bAimingRifle)
			return SightOpenAnim;

		return OpenAnim;
	}

	if (GRS9.MagAmmoRemaining == 1)
	{
		if (GRS9.bAimingRifle)
			return SightOpenRightAnim;

		return OpenRightAnim;
	}

	if (GRS9.bAimingRifle)
		return SightNormalAnim;

	return NormalAnim;
}


//=============================================================================
// GRS9 LASER START ANIMATION VALIDATION
//=============================================================================

simulated function bool IsGRS9LaserStartAnim(name AnimName)
{
	return
		AnimName == 'LoopStart' ||
		AnimName == 'LoopStartOpen' ||
		AnimName == 'LoopStartOpenRight' ||
		AnimName == 'LoopLongStart' ||
		AnimName == 'LoopLongStartOpen' ||
		AnimName == 'LoopLongStartOpenRight' ||
		AnimName == 'SightLoopStart' ||
		AnimName == 'SightLoopStartOpen' ||
		AnimName == 'SightLoopStartOpenRight' ||
		AnimName == 'SightLoopLongStart' ||
		AnimName == 'SightLoopLongStartOpen' ||
		AnimName == 'SightLoopLongStartOpenRight';
}


//=============================================================================
// GRS9 LASER END ANIMATION VALIDATION
//=============================================================================

simulated function bool IsGRS9LaserEndAnim(name AnimName)
{
	return
		AnimName == 'LoopEnd' ||
		AnimName == 'LoopEndOpen' ||
		AnimName == 'LoopEndOpenRight' ||
		AnimName == 'SightLoopEnd' ||
		AnimName == 'SightLoopEndOpen' ||
		AnimName == 'SightLoopEndOpenRight';
}


//=============================================================================
// LASER VALIDATION
//=============================================================================

simulated function bool CanStartGRS9Laser()
{
    if (GRS9Battery < GRS9MinimumBattery)
        return false;

    if (bGRS9LaserHeld || bGRS9LaserCharging ||
        bGRS9LaserActive || bGRS9LaserReversing)
        return false;

    return true;
}


//=============================================================================
// START LASER
//=============================================================================

simulated function StartGRS9Laser()
{
	local Weapon_GRS9DualPistol_Main GRS9;

	GRS9 = Weapon_GRS9DualPistol_Main(Weapon);

	if (GRS9 == None || !CanStartGRS9Laser())
		return;

	bGRS9LaserHeld = true;
	bGRS9LaserCharging = true;
	bGRS9LaserActive = false;

	GRS9Heat = 0.0;
	GRS9NextImpactTime = 0.0;
	GRS9DamageAccumulator = 0.0;

	if (GRS9.CurrentWeaponMode == 2)
	{
		GRS9ChargeDuration = GRS9OverchargeTime;

		GRS9.PlayAnim(GetGRS9LaserAnim(
			'LoopLongStart',
			'LoopLongStartOpen',
			'LoopLongStartOpenRight',
			'SightLoopLongStart',
			'SightLoopLongStartOpen',
			'SightLoopLongStartOpenRight'), 1.0, 0.0);
	}
	else
	{
		GRS9ChargeDuration = GRS9QuickChargeTime;

		GRS9.PlayAnim(GetGRS9LaserAnim(
			'LoopStart',
			'LoopStartOpen',
			'LoopStartOpenRight',
			'SightLoopStart',
			'SightLoopStartOpen',
			'SightLoopStartOpenRight'), 1.0, 0.0);
	}

	GRS9.AmbientSound = GRS9ChargeSound;
}


//=============================================================================
// STOP LASER
//=============================================================================

simulated function StopGRS9Laser()
{
	local Weapon_GRS9DualPistol_Main GRS9;

	GRS9 = Weapon_GRS9DualPistol_Main(Weapon);

	if (GRS9 == None)
		return;

	if (!bGRS9LaserHeld && !bGRS9LaserCharging && !bGRS9LaserActive)
		return;

	bGRS9LaserHeld = false;
	GRS9RechargeDelay = GRS9RechargeDelayTime;

	bGRS9HeatCooling = (GRS9Heat > 0.0);
	GRS9HeatCooldownDuration = 1.0;

	UpdateGRS9AttachmentLaser(false);
	DestroyGRS9Laser();

	if (bGRS9LaserCharging)
	{
		StartGRS9LaserReverse();
		GRS9.AmbientSound = None;
		return;
	}

	bGRS9LaserActive = false;
	GRS9.AmbientSound = None;

	GRS9.PlayAnim(GetGRS9LaserAnim(
		'LoopEnd',
		'LoopEndOpen',
		'LoopEndOpenRight',
		'SightLoopEnd',
		'SightLoopEndOpen',
		'SightLoopEndOpenRight'), 1.0, 0.0);
}


//=============================================================================
// REVERSE LASER CHARGE ANIMATION
//=============================================================================

simulated function StartGRS9LaserReverse()
{
	local Weapon_GRS9DualPistol_Main GRS9;
	local name AnimName;
	local float AnimFrame, AnimRate;

	GRS9 = Weapon_GRS9DualPistol_Main(Weapon);

	if (GRS9 == None)
		return;

	GRS9.GetAnimParams(0, AnimName, AnimFrame, AnimRate);

	if (!IsGRS9LaserStartAnim(AnimName))
	{
		bGRS9LaserCharging = false;
		bGRS9LaserReversing = false;

		GRS9.PlayIdle();
		return;
	}

	GRS9ReverseDuration = 1.0;

	bGRS9LaserHeld = false;
	bGRS9LaserCharging = false;
	bGRS9LaserActive = false;
	bGRS9LaserReversing = true;

	GRS9ReverseFrame = AnimFrame;

	GRS9.StopAnimating();
	GRS9.SetAnimFrame(GRS9ReverseFrame, 0);
}


//=============================================================================
// ANIMATION END
//=============================================================================

simulated function bool GRS9AnimEnd(int Channel)
{
	local Weapon_GRS9DualPistol_Main GRS9;
	local name AnimName;
	local float Frame, Rate;

	if (Channel != 0)
		return false;

	GRS9 = Weapon_GRS9DualPistol_Main(Weapon);

	if (GRS9 == None)
		return false;

	GRS9.GetAnimParams(0, AnimName, Frame, Rate);

	if (IsGRS9LaserStartAnim(AnimName))
	{
		if (bGRS9LaserHeld && bGRS9LaserCharging && GRS9Heat >= 1.0)
			ActivateGRS9Laser();

		return true;
	}

	if (IsGRS9LaserEndAnim(AnimName))
	{
		bGRS9LaserHeld = false;
		bGRS9LaserCharging = false;
		bGRS9LaserActive = false;
		bGRS9LaserReversing = false;

		GRS9.AmbientSound = None;
		GRS9.PlayIdle();

		return true;
	}

	return false;
}


//=============================================================================
// UPDATE LASER
//=============================================================================

simulated function UpdateGRS9Laser(float dt)
{
	local Weapon_GRS9DualPistol_Main GRS9;

	GRS9 = Weapon_GRS9DualPistol_Main(Weapon);

	if (GRS9 == None)
		return;

	//=========================================================
	// BATTERY DRAIN AND LASER DAMAGE
	//=========================================================

	if (bGRS9LaserActive)
	{
		if (GRS9.CurrentWeaponMode == 2)
			GRS9Battery -= dt * GRS9OverchargeBatteryDrain;
		else
			GRS9Battery -= dt * GRS9QuickBatteryDrain;

		GRS9Battery = FMax(GRS9Battery, 0.0);

		// Apply damage at the configured interval.
		if (GRS9ImpactInterval > 0.0)
		{
			GRS9DamageAccumulator += dt;

			while (GRS9DamageAccumulator >= GRS9ImpactInterval && bGRS9LaserActive)
			{
				DoGRS9LaserDamage();
				GRS9DamageAccumulator -= GRS9ImpactInterval;
			}
		}

		if (GRS9Battery <= 0.0)
			StopGRS9Laser();
			
		//=========================================================
		// LASER MUZZLE FLASH
		//=========================================================

		if (GRS9.Level.TimeSeconds >= GRS9NextFlashTime)
		{
			TriggerGRS9LaserFlash();

			GRS9NextFlashTime = GRS9.Level.TimeSeconds + GRS9FlashInterval;
		}
	}

	//=========================================================
	// BATTERY RECHARGE
	//=========================================================

	else if (!bGRS9LaserHeld)
	{
		if (GRS9RechargeDelay > 0.0)
		{
			GRS9RechargeDelay = FMax(GRS9RechargeDelay - dt, 0.0);
		}
		else
		{
			GRS9Battery = FMin(GRS9Battery + (dt * GRS9BatteryRechargeRate), GRS9BatteryCapacity);
		}
	}

	//=========================================================
	// CHARGE GAUGE
	//=========================================================

	if (bGRS9LaserCharging && GRS9ChargeDuration > 0.0)
	{
		GRS9Heat += dt / GRS9ChargeDuration;
		GRS9Heat = FMin(GRS9Heat, 1.0);

		if (GRS9Heat >= 1.0)
			ActivateGRS9Laser();
	}

	//=========================================================
	// HEAT COOLDOWN
	//=========================================================

	if (bGRS9HeatCooling && GRS9HeatCooldownDuration > 0.0)
	{
		GRS9Heat -= dt / GRS9HeatCooldownDuration;
		GRS9Heat = FMax(GRS9Heat, 0.0);

		if (GRS9Heat <= 0.0)
			bGRS9HeatCooling = false;
	}


	//=========================================================
	// REVERSE CHARGE ANIMATION
	//=========================================================

	if (!bGRS9LaserReversing)
		return;

	GRS9ReverseFrame -= dt / GRS9ReverseDuration;
	GRS9ReverseFrame = FMax(GRS9ReverseFrame, 0.0);

	GRS9.SetAnimFrame(GRS9ReverseFrame, 0);

	if (GRS9ReverseFrame <= 0.0)
	{
		bGRS9LaserReversing = false;
		bGRS9LaserHeld = false;
		bGRS9LaserCharging = false;
		bGRS9LaserActive = false;

		GRS9.PlayIdle();
	}
}


//=============================================================================
// RESET LASER
//=============================================================================

simulated function ResetGRS9Laser()
{
	local Weapon_GRS9DualPistol_Main GRS9;

	GRS9 = Weapon_GRS9DualPistol_Main(Weapon);

	bGRS9LaserHeld = false;
	bGRS9LaserCharging = false;
	bGRS9LaserActive = false;
	bGRS9LaserReversing = false;
	bGRS9HeatCooling = false;

	GRS9Heat = 0.0;
	GRS9Battery = 0.0;
	GRS9RechargeDelay = 0.0;
	GRS9NextImpactTime = 0.0;

	if (GRS9 != None)
		GRS9.AmbientSound = None;
		
	UpdateGRS9AttachmentLaser(false);
	
	DestroyGRS9Laser();
}


//=============================================================================
// GRS9 LASER DAMAGE
//=============================================================================

function DoGRS9LaserDamage()
{
	local Weapon_GRS9DualPistol_Main GRS9;
	local vector LaserStart, LaserEnd;
	local vector HitLocation, HitNormal, LaserDirection;
	local Actor HitActor;
	local array<int> HitPoints;
	local KFPawn HitPawn;
	local float Damage;

	if (Instigator == None || Instigator.Role != ROLE_Authority || !bGRS9LaserActive)
		return;

	GRS9 = Weapon_GRS9DualPistol_Main(Weapon);

	if (GRS9 == None || GRS9ImpactInterval <= 0.0)
		return;

	LaserStart = GetGRS9LaserStart();
	LaserDirection = Normal(vector(Instigator.GetViewRotation()));
	LaserEnd = LaserStart + LaserDirection * GRS9LaserRange;

	HitActor = Instigator.HitPointTrace(HitLocation, HitNormal, LaserEnd, HitPoints, LaserStart,, 1);

	if (HitActor == None || HitActor == Instigator || HitActor.Base == Instigator || HitActor.bWorldGeometry)
		return;

	if (GRS9.CurrentWeaponMode == 2)
		Damage = GRS9OverchargeDamagePerSecond * GRS9ImpactInterval;
	else
		Damage = GRS9QuickDamagePerSecond * GRS9ImpactInterval;

	HitPawn = KFPawn(HitActor);

	if (HitPawn != None)
	{
		if (!HitPawn.bDeleteMe)
			HitPawn.ProcessLocationalDamage(Damage, Instigator, HitLocation, Momentum * LaserDirection, DamageType, HitPoints);
	}
	else
	{
		HitActor.TakeDamage(Damage, Instigator, HitLocation, Momentum * LaserDirection, DamageType);
	}
}


//=============================================================================
// DRAW GRS9 LASER
//=============================================================================

simulated function DrawGRS9Laser(Canvas C)
{
	local Weapon_GRS9DualPistol_Main GRS9;
	local vector LaserStart, LaserEnd, LaserDrawEnd;
	local vector HitLocation, HitNormal;
	local vector LaserScale;
	local rotator LaserRotation;
	local Actor HitActor;
	local Material HitMat;
	local int HitSurface;
	local float LaserLength, LaserWidth, ImpactScale;
	local class<Weapon_GRS9DualPistol_LaserImpactManager> ImpactManagerClass;
	local Weapon_GRS9DualPistol_LaserImpactManager ImpactManager;

	GRS9 = Weapon_GRS9DualPistol_Main(Weapon);

	if (BallisticWeapon(Weapon) != None && BallisticWeapon(Weapon).bBWThirdPersonCamera)
	{
		DestroyGRS9Laser();
		return;
	}

	if (GRS9 == None || !bGRS9LaserActive || Instigator == None)
	{
		DestroyGRS9Laser();
		return;
	}

	if (GRS9LaserActorClass == None)
		return;

	if (GRS9LaserActor == None)
		GRS9LaserActor = GRS9.Spawn(GRS9LaserActorClass, GRS9);

	if (GRS9LaserActor == None)
		return;

	//=========================================================
	// LASER TRACE
	//=========================================================

	LaserStart = GetGRS9LaserStart();
	
	LaserEnd = LaserStart + vector(Instigator.GetViewRotation()) * GRS9LaserRange;

	HitActor = GRS9.Trace(HitLocation, HitNormal, LaserEnd, LaserStart, true,, HitMat);

	if (HitActor != None)
	{
		LaserEnd = HitLocation;

		//=====================================================
		// LASER IMPACT EFFECTS
		//=====================================================

		if (GRS9.Level.TimeSeconds >= GRS9NextImpactTime)
		{
			ImpactManagerClass = class'Weapon_GRS9DualPistol_LaserImpactManager';

			if (GRS9.CurrentWeaponMode == 2)
				ImpactScale = GRS9OverchargeImpactScale;
			else
				ImpactScale = GRS9QuickImpactScale;

			if (ImpactManagerClass != None)
			{
				HitSurface = 0;

				if (HitMat != None)
					HitSurface = HitMat.SurfaceType;

				ImpactManager = GRS9.Spawn(ImpactManagerClass, GRS9,, LaserEnd, Rotator(HitNormal));

				if (ImpactManager != None)
				{
					ImpactManager.GRS9EffectScale = ImpactScale;
					ImpactManager.Initialize(HitSurface, HitNormal);
				}
			}

			GRS9NextImpactTime = GRS9.Level.TimeSeconds + FMax(FireRate, 0.001);
		}
	}

	//=========================================================
	// CONVERT ENDPOINT TO DISPLAY FOV
	//=========================================================

	LaserDrawEnd = GRS9.ConvertFOVs(
		LaserEnd,
		Instigator.Controller.FovAngle,
		GRS9.DisplayFOV,
		400
	);

	LaserLength = VSize(LaserDrawEnd - LaserStart);

	if (LaserLength < 1.0)
		return;

	//=========================================================
	// LASER WIDTH
	//=========================================================

	if (GRS9.CurrentWeaponMode == 2)
		LaserWidth = GRS9OverchargeLaserWidth;
	else
		LaserWidth = GRS9LaserWidth;

	//=========================================================
	// DRAW LASER
	//=========================================================

	LaserRotation = Rotator(LaserDrawEnd - LaserStart);

	LaserScale.X = LaserLength / 128;
	LaserScale.Y = LaserWidth;
	LaserScale.Z = LaserWidth;

	GRS9LaserActor.SetLocation(LaserStart);
	GRS9LaserActor.SetRotation(LaserRotation);
	GRS9LaserActor.SetDrawScale3D(LaserScale);

	C.DrawActor(GRS9LaserActor, false, false, GRS9.DisplayFOV);
}

simulated function vector GetGRS9LaserStart()
{
	local Weapon_GRS9DualPistol_Attachment GRS9Attachment;

	if (BallisticWeapon(Weapon) != None && BallisticWeapon(Weapon).bBWThirdPersonCamera)
	{
		GRS9Attachment = Weapon_GRS9DualPistol_Attachment(Weapon.ThirdPersonActor);

		if (GRS9Attachment != None)
			return GRS9Attachment.GetGRS9LaserOrigin();
	}

	return Weapon.GetBoneCoords(GRS9LaserBone).Origin;
}


//=============================================================================
// UPDATE THIRD-PERSON LASER STATE
//=============================================================================

simulated function UpdateGRS9AttachmentLaser(bool bActive)
{
	local Weapon_GRS9DualPistol_Attachment GRS9Attachment;

	if (Weapon == None)
		return;

	GRS9Attachment = Weapon_GRS9DualPistol_Attachment(Weapon.ThirdPersonActor);

	if (GRS9Attachment != None)
		GRS9Attachment.SetGRS9LaserState(bActive, Weapon_GRS9DualPistol_Main(Weapon).CurrentWeaponMode);
}


//=============================================================================
// DESTROY LASER
//=============================================================================

simulated function DestroyGRS9Laser()
{
	if (GRS9LaserActor != None)
	{
		GRS9LaserActor.Destroy();
		GRS9LaserActor = None;
	}
}


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
	GRS9FlashInterval=0.100000
	FireRate=0.020000
	AmmoPerFire=0
	bWaitForRelease=True
	FlashEmitterClass=None
	GRS9LaserFlashEmitterClass=Class'BW_WD004_KF.Weapon_GRS9DualPistol_LaserFlashEmitter'
	BrassClass=None
	ShellEjectClass=None
	bAttachSmokeEmitter=False

	GRS9LaserActorClass=Class'BW_WD004_KF.Weapon_GRS9DualPistol_LaserActor'
	GRS9LaserBone="tip2"

	GRS9LaserRange=10000.000000
	GRS9LaserWidth=2.000000
	GRS9OverchargeLaserWidth=4.000000

	GRS9QuickChargeTime=0.500000
	GRS9OverchargeTime=1.500000

	GRS9BatteryCapacity=100.000000
	GRS9MinimumBattery=20.000000
	GRS9QuickBatteryDrain=20.000000
	GRS9OverchargeBatteryDrain=100.000000
	GRS9BatteryRechargeRate=5.000000
	GRS9RechargeDelayTime=2.000000

	GRS9ImpactInterval=0.200000

	GRS9Battery=0.000000
	GRS9RechargeDelay=0.000000

	GRS9ChargeSound=Sound'BWKF_WD004_GRS9_SN.GRS9.Glk-Charge'
	GRS9LaserBurnSound=Sound'BWKF_WD004_GRS9_SN.GRS9.Glk-LaserBurn'
	GRS9LaserFireSound=Sound'BWKF_WD004_GRS9_SN.GRS9.Glk-LaserFire'
	
	GRS9QuickDamagePerSecond=50.000000
	GRS9OverchargeDamagePerSecond=200.000000

	GRS9QuickImpactScale=0.500000
	GRS9OverchargeImpactScale=1.000000
}