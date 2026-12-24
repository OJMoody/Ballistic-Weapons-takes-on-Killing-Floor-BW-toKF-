class Weapon_MarlinEliteRifle_MeleeFire extends BallisticMeleeFire;

function UpdateMeleeAnimation()
{
    local BallisticWeapon BW;

    if (ThisModeNum != 2)
        return;

    BW = BallisticWeapon(Weapon);

    if (BW != None && BW.MagAmmoRemaining <= 0)
    {
        if (Weapon.HasAnim('MeleePrepEmpty'))
            PreFireAnim = 'MeleePrepEmpty';
        else
            PreFireAnim = MeleePrepAnim;

        if (Weapon.HasAnim('MeleeFireEmpty'))
            FireAnim = 'MeleeFireEmpty';
        else
            FireAnim = MeleeFireAnim;
    }
    else
    {
        PreFireAnim = MeleePrepAnim;
        FireAnim = MeleeFireAnim;
    }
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

	DamageMin=60.000000
	DamageMax=60.000000
	Momentum=100.000000

	MaxBonusHoldTime=1.500000
	ChargeDamageBonusFactor=1.000000

	bCanBackstab=True
	FlankDamageMult=1.150000
	BackDamageMult=1.300000

	FireSound=Sound'BWKF_WD002_Marlin_SN.Marlin.Mar-Melee'
	StereoFireSoundRef="BWKF_WD002_Marlin_SN.Marlin.Mar-Melee"
	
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