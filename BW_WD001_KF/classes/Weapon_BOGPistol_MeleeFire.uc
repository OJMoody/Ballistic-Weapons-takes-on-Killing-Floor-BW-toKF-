class Weapon_BOGPistol_MeleeFire extends BallisticMeleeFire;


//=============================================================================
// AMMO
//=============================================================================

simulated function bool HasAmmo()
{
	local Weapon_BOGPistol_Main BOGP;

	BOGP = Weapon_BOGPistol_Main(Weapon);

	if (BOGP != None && BOGP.bChangingFireMode)
		return false;

	return true;
}


//=============================================================================
// MELEE ANIMATION
//=============================================================================

simulated function bool AllowFire()
{
	local Weapon_BOGPistol_Main BOGP;

	BOGP = Weapon_BOGPistol_Main(Weapon);

	if (BOGP != None && BOGP.bChangingFireMode)
		return false;

	return Super.AllowFire();
}

function UpdateMeleeAnimation()
{
	local Weapon_BOGPistol_Main BOGP;

	BOGP = Weapon_BOGPistol_Main(Weapon);

	if (BOGP == None)
		return;

	if (BOGP.MagAmmoRemaining <= 0)
	{
		PreFireAnim = 'MeleePrepOpen';
		FireAnim = 'MeleeFireOpen';
	}
		else
	{
		PreFireAnim = MeleePrepAnim;
		FireAnim = MeleeFireAnim;
	}
}

function PlayMeleeHold()
{
	local Weapon_BOGPistol_Main BOGP;

	BOGP = Weapon_BOGPistol_Main(Weapon);

	if (BOGP != None && BOGP.bChangingFireMode)
		return;

	UpdateMeleeAnimation();

	Super.PlayMeleeHold();
}

function PlayPreFire()
{
	local Weapon_BOGPistol_Main BOGP;

	BOGP = Weapon_BOGPistol_Main(Weapon);

	if (BOGP != None && BOGP.bChangingFireMode)
		return;

	UpdateMeleeAnimation();

	Super.PlayPreFire();
}


//=============================================================================
// STRIKE
//=============================================================================

function PlayFiring()
{
	Super.PlayFiring();
}


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
	SwipePoints(0)=(Weight=3,Offset=(Pitch=2048,Yaw=2048))
	SwipePoints(1)=(Weight=1,Offset=(Pitch=1000,Yaw=1000))
	SwipePoints(2)=(Weight=2)
	SwipePoints(3)=(Weight=1,Offset=(Pitch=-1000,Yaw=-1000))
	SwipePoints(4)=(Weight=3,Offset=(Pitch=-2048,Yaw=-2048))

	WallHitPoint=2
	NumSwipePoints=5

	TraceExtent=(X=0.000000,Y=15.000000,Z=15.000000)
	TraceRange=140.000000

	DamageMin=35.000000
	DamageMax=35.000000
	Momentum=100.000000

	MaxBonusHoldTime=1.500000
	ChargeDamageBonusFactor=1.000000

	bCanBackstab=True
	FlankDamageMult=1.150000
	BackDamageMult=1.300000

	FireSound=Sound'BWKF_WD001_M806_SN.M806.M806MeleeFire'
	StereoFireSoundRef="BWKF_WD001_M806_SN.M806.M806MeleeFire"

	bFireOnRelease=True
	bWaitForRelease=True
	bModeExclusive=True

	FireRate=0.450000
	AmmoPerFire=0

	PreFireAnim="MeleePrep"
	FireAnim="MeleeFire"
	FireAnimRate=1.000000
	TweenTime=0.100000
}