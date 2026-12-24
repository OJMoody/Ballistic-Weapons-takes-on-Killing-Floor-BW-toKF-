class Weapon_GRS9DualPistol_MeleeFire extends BallisticMeleeFire;


//=============================================================================
// AMMO
//=============================================================================

simulated function bool HasAmmo()
{
	return true;
}


//=============================================================================
// MELEE ANIMATION
//=============================================================================

function UpdateMeleeAnimation()
{
	local Weapon_GRS9DualPistol_Main GRS9;

	GRS9 = Weapon_GRS9DualPistol_Main(Weapon);

	if (GRS9 == None)
		return;

	if (GRS9.MagAmmoRemaining <= 0)
	{
		PreFireAnim = 'MeleePrepOpen';
		FireAnim = 'MeleeFireOpen';
	}
	else if (GRS9.MagAmmoRemaining == 1)
	{
		PreFireAnim = 'MeleePrepOpenRight';
		FireAnim = 'MeleeFireOpenRight';
	}
	else
	{
		PreFireAnim = 'MeleePrep';
		FireAnim = 'MeleeFire';
	}
}


//=============================================================================
// PREP
//=============================================================================

function PlayMeleeHold()
{
	UpdateMeleeAnimation();

	Super.PlayMeleeHold();
}

function PlayPreFire()
{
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

	DamageMin=45.000000
	DamageMax=45.000000
	Momentum=100.000000

	MaxBonusHoldTime=1.500000
	ChargeDamageBonusFactor=1.000000

	bCanBackstab=True
	FlankDamageMult=1.150000
	BackDamageMult=1.300000

	FireSound=Sound'BWKF_WD004_GRS9_SN.GRS9.Glk-MeleeFire'
	StereoFireSoundRef="BWKF_WD004_GRS9_SN.GRS9.Glk-MeleeFire"

	bFireOnRelease=True
	bWaitForRelease=True
	bModeExclusive=True

	FireRate=0.450000
	AmmoPerFire=0

	MeleePrepAnim="MeleePrep"
	MeleeFireAnim="MeleeFire"

	FireAnimRate=1.000000
	TweenTime=0.100000
}