class BW_Camo extends Object
    abstract
    HideDropDown
    CacheExempt;

//=============================================================================
// MATERIAL ASSIGNMENT
//=============================================================================

struct BW_CamoMaterial
{
    var() int MaterialIndex;
    var() string MaterialReference;
};

//=============================================================================
// CAMO INFORMATION
//=============================================================================

var() string CamoName;

// First-person weapon materials
var() array<BW_CamoMaterial> FirstPersonMaterials;

// Third-person weapon materials
var() array<BW_CamoMaterial> ThirdPersonMaterials;

// Dropped weapon pickup materials
var() array<BW_CamoMaterial> PickupMaterials;

// Atelier preview materials
var() array<BW_CamoMaterial> AtelierMaterials;

// Additonal Attachments - A909, RX22A Ect
var() array<BW_CamoMaterial> ExtraAttachmentMaterials;

defaultproperties
{
}