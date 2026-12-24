class Weapon_RSDarkStar_Burner extends BallisticEmitter
    placeable;

//=============================================================================
// VARIABLES
//=============================================================================

var Actor Victim;
var float RemainingTime;

//=============================================================================
// INITIALIZATION
//=============================================================================

simulated function PostBeginPlay()
{
    Super.PostBeginPlay();

    Enable('Tick');
}

simulated function Initialize(Actor V)
{
    if (V == None)
        return;

    Victim = V;
    RemainingTime = 8.0;

    SetBase(Victim);
}

//=============================================================================
// REFRESH
// Original behaviour: +2 seconds per hit, maximum 10 seconds.
//=============================================================================

function Refresh()
{
    if (Role != ROLE_Authority)
        return;

    RemainingTime = FMin(RemainingTime + 2.0, 10.0);
}

//=============================================================================
// LIFETIME AND CLEANUP
//=============================================================================

simulated event Tick(float DT)
{
    if (Role != ROLE_Authority)
        return;

    if (Victim == None || Victim.bDeleteMe ||
        (Victim.PhysicsVolume != None && Victim.PhysicsVolume.bWaterVolume) ||
        (Pawn(Victim) != None && Pawn(Victim).Health <= 0))
    {
        Kill();
        return;
    }

    RemainingTime -= DT;

    if (RemainingTime <= 0.0)
        Kill();
}

//=============================================================================
// WATER
//=============================================================================

simulated function PhysicsVolumeChange(PhysicsVolume NewVolume)
{
    if (NewVolume != None && NewVolume.bWaterVolume)
        Kill();
}

//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    Begin Object Class=SpriteEmitter Name=SpriteEmitter4
        UseDirectionAs=PTDU_Up
        UseColorScale=True
        FadeOut=True
        FadeIn=True
        UseSizeScale=True
        UseRegularSizeScale=False
        BlendBetweenSubdivisions=True
        ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
        ColorScale(1)=(RelativeTime=0.300000,Color=(B=128,R=128,A=255))
        ColorScale(2)=(RelativeTime=0.550000,Color=(B=255,G=255,R=255,A=255))
        ColorScale(3)=(RelativeTime=1.000000,Color=(B=128,R=255,A=255))
        ColorMultiplierRange=(Y=(Min=0.500000),Z=(Min=0.800000))
        Opacity=0.650000
        FadeOutStartTime=0.397500
        FadeInEndTime=0.135000
        CoordinateSystem=PTCS_Relative
        MaxParticles=15
        StartLocationOffset=(X=-3.000000,Z=16.000000)
        StartLocationShape=PTLS_Sphere
        SphereRadiusRange=(Min=-16.000000,Max=16.000000)
        SizeScale(0)=(RelativeSize=0.800000)
        SizeScale(1)=(RelativeTime=1.000000,RelativeSize=1.500000)
        StartSizeRange=(X=(Min=15.000000,Max=15.000000),Y=(Min=35.000000,Max=65.000000),Z=(Min=50.000000,Max=50.000000))
        Texture=Texture'BWKF_Core_T.Particles.BlazingSubdivide'
        TextureUSubdivisions=4
        TextureVSubdivisions=2
        SecondsBeforeInactive=0.000000
        LifetimeRange=(Min=0.750000,Max=0.750000)
        StartVelocityRange=(Z=(Max=75.000000))
    End Object
    Emitters(0)=SpriteEmitter'BW_WD002_KF.Weapon_RSDarkStar_Burner.SpriteEmitter4'

    Begin Object Class=SpriteEmitter Name=SpriteEmitter5
        UseColorScale=True
        FadeOut=True
        FadeIn=True
        SpinParticles=True
        UseSizeScale=True
        UseRegularSizeScale=False
        UniformSize=True
        ColorScale(0)=(Color=(B=128,R=160,A=255))
        ColorScale(1)=(RelativeTime=0.646429,Color=(A=255))
        ColorScale(2)=(RelativeTime=1.000000,Color=(A=255))
        Opacity=0.450000
        FadeOutStartTime=1.120000
        FadeInEndTime=0.500000
        MaxParticles=30
        DetailMode=DM_SuperHigh
        StartLocationOffset=(Z=64.000000)
        SpinsPerSecondRange=(X=(Max=0.100000))
        StartSpinRange=(X=(Max=1.000000))
        SizeScale(0)=(RelativeSize=0.250000)
        SizeScale(1)=(RelativeTime=1.000000,RelativeSize=3.000000)
        StartSizeRange=(X=(Min=25.000000,Max=25.000000),Y=(Min=25.000000,Max=25.000000),Z=(Min=25.000000,Max=25.000000))
        DrawStyle=PTDS_AlphaBlend
        Texture=Texture'BWKF_Core_T.Particles.NewSmoke1f'
        SecondsBeforeInactive=0.000000
        LifetimeRange=(Min=2.000000,Max=2.000000)
        StartVelocityRange=(X=(Min=-25.000000,Max=25.000000),Y=(Min=-25.000000,Max=25.000000),Z=(Min=75.000000,Max=150.000000))
    End Object
    Emitters(1)=SpriteEmitter'BW_WD002_KF.Weapon_RSDarkStar_Burner.SpriteEmitter5'

    Begin Object Class=SpriteEmitter Name=SpriteEmitter6
        FadeOut=True
        FadeIn=True
        SpinParticles=True
        UniformSize=True
        ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
        ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
        ColorMultiplierRange=(Y=(Min=0.000000,Max=0.750000),Z=(Min=0.750000))
        FadeOutStartTime=0.135000
        FadeInEndTime=0.050000
        CoordinateSystem=PTCS_Relative
        MaxParticles=3
        StartLocationRange=(Z=(Min=-25.000000,Max=40.000000))
        StartSpinRange=(X=(Max=1.000000))
        StartSizeRange=(X=(Min=25.000000,Max=55.000000),Y=(Min=25.000000,Max=55.000000),Z=(Min=25.000000,Max=55.000000))
        Texture=Texture'BWKF_Core_T.Particles.FlareB1'
        SecondsBeforeInactive=0.000000
        LifetimeRange=(Min=0.500000,Max=0.500000)
    End Object
    Emitters(2)=SpriteEmitter'BW_WD002_KF.Weapon_RSDarkStar_Burner.SpriteEmitter6'

    AutoDestroy=True
    Physics=PHYS_Trailer
    RemoteRole=ROLE_SimulatedProxy
    AmbientSound=Sound'BWKF_WD002_RSDS_SN.RSDS.Dark-Immolation'
    bFullVolume=True
    SoundVolume=255
    SoundRadius=128.000000
    bNotOnDedServer=False
    bNetTemporary=False
}