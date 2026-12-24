class Weapon_AH250Pistol_MeleeFire extends BallisticMeleeFire;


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

simulated function bool AllowFire()
{
	local Weapon_AH250Pistol_Main AH250;

	AH250 = Weapon_AH250Pistol_Main(Weapon);

	if (AH250 != None)
	{
		if (AH250.bLaserToggleInProgress)
			return false;
	}

	return Super.AllowFire();
}

function UpdateMeleeAnimation()
{
	local Weapon_AH250Pistol_Main AH250;

	AH250 = Weapon_AH250Pistol_Main(Weapon);

	if (AH250 == none)
		return;

	if (AH250.IsChamberOpen())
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


//=============================================================================
// PRE-FIRE
//=============================================================================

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
	UpdateMeleeAnimation();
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

	FireSound=Sound'BWKF_WD005_AH250_SN.AH250.Eagle-Melee'
	StereoFireSoundRef="BWKF_WD005_AH250_SN.AH250.Eagle-Melee"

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