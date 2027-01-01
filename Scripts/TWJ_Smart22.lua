-- TaiheWuji iPad test 0.9.42. All positions are absolute map cells after expansion.
local M=GameMain:NewMod("TWJ_Smart22")
local X=CS.XiaWorld
local defs={{"Wall","Item_JadeBlock",3},{"Door","Item_JadeBlock",3},{"Bed","Item_DarksteelBlock",3},{"Building_SmallVase","Item_JadeBlock",3},{"Building_ItemShelf","Item_LingCrystalBlock",3},{"Door","Item_JadeBlock",2},{"MedicineTable","Item_DarksteelBlock",3},{"StreetLight","Item_JadeBlock",3},{"HandWorkTable","Item_DarksteelBlock",3},{"PuppetPlace",nil,3},{"Table","Item_DarksteelBlock",3},{"Door","Item_JadeBlock",4},{"Kitchen","Item_DarksteelBlock",3},{"CalligraphyTable","Item_DarksteelBlock",3},{"Building_Screen1","Item_JadeBlock",3},{"Building_BookShelf","Item_JadeBlock",3},{"GuzhengTable","Item_DarksteelBlock",3},{"GoTable","Item_DarksteelBlock",3},{"CageShelf","Item_DarksteelBlock",3},{"Wall","Item_LingCrystalBlock",3},{"Door","Item_LingCrystalBlock",3},{"Building_MagicCushion","Item_LingCrystalBlock",3},{"StreetLight","Item_LingCrystalBlock",3},{"Building_BookShelf","Item_LingCrystalBlock",3},{"Building_SmallVase","Item_LingCrystalBlock",3},{"Building_StoneLion","Item_LingCrystalBlock",3},{"FengShui","Item_DarksteelBlock",3},{"StoneMaker","Item_DarksteelBlock",3},{"Door","Item_LingCrystalBlock",1},{"RefiningCushion","Item_DarksteelBlock",3},{"DanStove","Item_DarksteelBlock",3},{"Building_SacrificialTable","Item_DarksteelBlock",3},{"Building_BookShelf_CangJing","Item_LingCrystalBlock",3},{"Building_StoneLion","Item_JadeBlock",3},{"Wall","Item_DarksteelBlock",3},{"Door","Item_DarksteelBlock",4},{"CalligraphyTable","Item_RoughWoodBlock",3},{"Building_SmallVase","Item_DarksteelBlock",3}}
local rooms={{30,47,7,7,1,2,3,0,3,1,4,3,5,4,4,2,4,4,4,4,5,1,1,5,5,1},{24,47,5,7,1,6,4,3,7,2,4,4,3,4,5,1,1},{26,100,7,7,1,2,3,0,5,1,3,5,1,5,5,3,3,5,3,5,5,5,3,5,5,5,8,1,1,8,5,1},{78,26,9,7,1,6,8,3,9,2,4,9,5,4,4,1,4,4,7,4,10,2,1,10,4,1,10,6,1},{21,26,9,7,1,2,4,0,11,2,3,11,6,3,4,1,4,4,7,4,8,1,1,8,7,1,4,1,5,4,7,5},{12,26,7,7,1,12,0,3,13,3,3,4,2,4,4,5,4,8,1,1},{89,100,7,7,1,6,6,3,14,2,4,14,5,4,4,3,4,4,4,3,5,1,1,5,4,1},{39,47,9,7,1,2,4,0,11,4,3,4,3,4,4,5,4,5,1,4,5,7,4,8,1,1,8,7,1},{7,87,7,7,1,2,3,0,3,2,4,4,1,4,4,4,2,8,5,1,5,5,4,15,1,1,16,4,4},{18,87,7,7,1,2,3,0,3,2,4,4,1,4,4,4,2,8,5,1,5,5,4,15,1,1,16,4,4},{29,87,7,7,1,2,3,0,3,2,4,4,1,4,4,4,2,8,5,1,5,5,4,15,1,1,16,4,4},{58,87,7,7,1,2,3,0,3,2,4,4,1,4,4,4,2,8,5,1,5,5,4,15,1,1,16,4,4},{88,55,11,9,1,2,5,0,8,1,7,8,9,7,17,3,6,17,8,6,18,3,4,18,8,4,19,3,2,19,8,2,4,1,5,4,9,5,4,2,3,4,8,3},{67,34,15,15,20,21,7,0,22,7,7,5,7,9,23,1,1,24,1,2,24,1,3,23,1,4,24,1,5,24,1,9,23,1,10,24,1,11,24,1,12,23,1,13,24,2,1,23,2,2,25,2,3,25,2,4,26,2,5,26,2,9,25,2,10,25,2,11,23,2,12,24,2,13,24,3,1,25,3,2,25,3,12,24,3,13,23,4,1,25,4,2,25,4,12,23,4,13,24,5,1,26,5,2,26,5,12,24,5,13,24,9,1,26,9,2,26,9,12,24,9,13,23,10,1,25,10,2,25,10,12,23,10,13,24,11,1,25,11,2,25,11,12,24,11,13,24,12,1,23,12,2,25,12,3,25,12,4,26,12,5,26,12,9,25,12,10,25,12,11,23,12,12,24,12,13,23,13,1,24,13,2,24,13,3,23,13,4,24,13,5,24,13,9,23,13,10,24,13,11,24,13,12,23,13,13},{42,35,9,9,1,2,4,0,27,4,4,4,2,4,4,5,4,8,1,1,8,7,1,4,1,7,4,7,7,4,1,2,4,7,2},{32,26,9,7,1,2,4,0,3,1,2,3,1,5,3,3,2,3,3,5,3,5,2,3,5,5,3,7,2,3,7,5,4,1,3,4,7,3},{68,26,9,7,1,6,8,3,9,2,4,28,5,4,4,1,4,4,7,4},{89,26,7,7,20,29,3,6,5,1,5,5,5,5,25,1,1,25,5,1,25,1,2,25,5,2},{84,35,9,11,1,6,8,5,30,4,5,4,2,5,4,6,5,8,1,2,8,7,2},{95,35,9,11,1,6,8,5,31,3,5,4,1,5,4,6,5,8,1,2,8,7,2,4,1,1,4,7,1,4,1,9,4,7,9,4,1,8,4,7,8},{38,55,11,9,1,2,5,0,32,5,5,4,3,5,4,7,5,8,1,1,8,9,1,4,1,7,4,9,7,4,1,2,4,9,2,4,1,6,4,9,6},{24,55,11,9,1,2,5,0,3,2,5,3,8,5,4,3,5,4,7,5,11,5,3,8,1,1,8,9,1,4,1,7,4,9,7,4,1,2,4,9,2,4,1,6,4,9,6},{18,35,11,11,20,21,5,0,5,2,3,5,2,7,5,4,3,5,4,7,5,6,3,5,6,7,5,8,3,5,8,7,8,1,1,8,9,1,25,1,9,25,9,9,25,1,2,25,9,2,25,1,8,25,9,8,25,2,1,25,8,1,25,2,9,25,8,9},{30,35,11,11,20,21,5,0,8,1,1,33,1,3,33,1,5,33,1,7,33,1,9,33,2,3,33,2,5,33,2,7,33,2,9,33,3,3,33,3,5,33,3,7,33,3,9,33,4,3,33,4,5,33,4,7,33,4,9,33,6,3,33,6,5,33,6,7,33,6,9,33,7,3,33,7,5,33,7,7,33,7,9,33,8,3,33,8,5,33,8,7,33,8,9,8,9,1,33,9,3,33,9,5,33,9,7,33,9,9},{7,35,9,9,20,29,4,8,5,1,2,5,1,5,5,3,2,5,3,5,5,5,2,5,5,5,5,7,2,5,7,5,8,1,7,8,7,7},{107,35,9,9,20,29,4,8,5,1,2,5,1,5,5,3,2,5,3,5,5,5,2,5,5,5,5,7,2,5,7,5,8,1,7,8,7,7},{7,48,15,15,20,21,7,0,5,3,4,5,3,10,5,5,4,5,5,10,5,9,4,5,9,10,5,11,4,5,11,10,34,4,2,34,10,2,8,1,7,8,13,7,25,1,1,25,13,1,25,1,13,25,13,13,25,1,2,25,13,2,25,1,12,25,13,12,25,2,1,25,12,1,25,2,13,25,12,13,25,1,3,25,13,3,25,1,11,25,13,11,25,3,1,25,11,1,25,3,13,25,11,13,25,1,4,25,13,4,25,1,10,25,13,10,25,4,1,25,10,1,25,4,13,25,10,13},{101,48,15,15,20,29,7,14,5,2,3,5,2,6,5,2,9,5,2,12,5,4,3,5,4,6,5,4,9,5,4,12,5,6,3,5,6,6,5,6,9,5,6,12,5,8,3,5,8,6,5,8,9,5,8,12,5,10,3,5,10,6,5,10,9,5,10,12,5,12,3,5,12,6,5,12,9,5,12,12,8,1,1,8,13,1,25,1,13,25,13,13,25,1,2,25,13,2,25,1,12,25,13,12,25,2,1,25,12,1,25,2,13,25,12,13,25,1,3,25,13,3,25,1,11,25,13,11},{74,55,11,9,20,21,5,0,22,5,4,8,1,1,8,9,1,15,2,6,15,7,6,25,1,7,25,9,7,25,1,2,25,9,2,25,1,6,25,9,6,25,2,1,25,8,1},{51,50,21,13,20,21,10,0,22,10,8,15,7,10,15,12,10,34,6,2,34,14,2,8,2,2,8,2,6,8,2,10,8,18,2,8,18,6,8,18,10,5,5,5,5,5,8,5,15,5,5,15,8,25,1,1,25,19,1,25,1,11,25,19,11,25,1,2,25,19,2,25,1,10,25,19,10,25,2,1,25,18,1,25,2,11,25,18,11,25,1,3,25,19,3,25,1,9,25,19,9,25,3,1,25,17,1,25,3,11,25,17,11,25,1,4,25,19,4,25,1,8,25,19,8,25,4,1,25,16,1,25,4,11,25,16,11,25,1,5,25,19,5,25,1,7,25,19,7},{28,111,9,9,20,21,4,0,5,1,5,5,7,5,5,1,3,5,7,3,8,1,1,8,7,1,15,3,7,25,1,7,25,7,7,25,1,2,25,7,2},{39,111,9,9,20,21,4,0,5,1,5,5,7,5,5,1,3,5,7,3,8,1,1,8,7,1,15,3,7,25,1,7,25,7,7,25,1,2,25,7,2},{36,100,9,9,20,21,4,0,5,1,5,5,7,5,5,1,3,5,7,3,8,1,1,8,7,1,15,3,7,25,1,7,25,7,7,25,1,2,25,7,2},{78,100,9,9,20,21,4,0,22,4,4,5,1,4,5,7,4,8,1,1,8,7,1,15,3,7,25,1,7,25,7,7,25,1,2,25,7,2,25,1,6,25,7,6},{75,111,9,9,20,21,4,0,22,4,4,5,1,4,5,7,4,8,1,1,8,7,1,15,3,7,25,1,7,25,7,7,25,1,2,25,7,2,25,1,6,25,7,6},{86,111,9,9,20,21,4,0,22,4,4,5,1,4,5,7,4,8,1,1,8,7,1,15,3,7,25,1,7,25,7,7,25,1,2,25,7,2,25,1,6,25,7,6},{11,69,13,13,20,21,6,0,5,5,8,5,6,8,5,7,8,5,4,6,5,8,6,5,4,5,5,8,5,5,7,4,5,5,4,25,1,1,25,11,1,25,1,11,25,11,11,25,1,2,25,11,2,25,1,10,25,11,10,25,2,1,25,10,1,25,2,11,25,10,11,25,1,3,25,11,3,25,1,9,25,11,9,25,3,1,25,9,1,25,3,11,25,9,11},{33,69,13,13,20,21,6,0,5,5,8,5,6,8,5,7,8,5,4,6,5,8,6,5,4,5,5,8,5,5,7,4,5,5,4,25,1,1,25,11,1,25,1,11,25,11,11,25,1,2,25,11,2,25,1,10,25,11,10,25,2,1,25,10,1,25,2,11,25,10,11,25,1,3,25,11,3,25,1,9,25,11,9,25,3,1,25,9,1,25,3,11,25,9,11},{55,69,13,13,20,21,6,0,5,5,8,5,6,8,5,7,8,5,4,6,5,8,6,5,4,5,5,8,5,5,7,4,5,5,4,25,1,1,25,11,1,25,1,11,25,11,11,25,1,2,25,11,2,25,1,10,25,11,10,25,2,1,25,10,1,25,2,11,25,10,11,25,1,3,25,11,3,25,1,9,25,11,9,25,3,1,25,9,1,25,3,11,25,9,11},{77,69,13,13,20,21,6,0,5,5,8,5,6,8,5,7,8,5,4,6,5,8,6,5,4,5,5,8,5,5,7,4,5,5,4,25,1,1,25,11,1,25,1,11,25,11,11,25,1,2,25,11,2,25,1,10,25,11,10,25,2,1,25,10,1,25,2,11,25,10,11,25,1,3,25,11,3,25,1,9,25,11,9,25,3,1,25,9,1,25,3,11,25,9,11},{99,69,13,13,20,21,6,0,5,5,8,5,6,8,5,7,8,5,4,6,5,8,6,5,4,5,5,8,5,5,7,4,5,5,4,25,1,1,25,11,1,25,1,11,25,11,11,25,1,2,25,11,2,25,1,10,25,11,10,25,2,1,25,10,1,25,2,11,25,10,11,25,1,3,25,11,3,25,1,9,25,11,9,25,3,1,25,9,1,25,3,11,25,9,11},{51,95,21,21,20,21,10,0,22,10,16,5,9,15,5,9,16,5,9,17,5,10,17,5,11,15,5,11,16,5,11,17,22,4,10,5,3,9,5,3,10,5,3,11,5,4,11,5,5,9,5,5,10,5,5,11,22,16,10,5,15,9,5,15,10,5,15,11,5,16,11,5,17,9,5,17,10,5,17,11,22,10,10,5,9,9,5,9,10,5,9,11,5,10,11,5,11,9,5,11,10,5,11,11,22,10,4,5,9,3,5,9,4,5,9,5,5,10,5,5,11,3,5,11,4,5,11,5,25,1,1,25,19,1,25,1,19,25,19,19,25,1,2,25,19,2,25,1,18,25,19,18,25,2,1,25,18,1,25,2,19,25,18,19,25,1,3,25,19,3,25,1,17,25,19,17,25,3,1,25,17,1,25,3,19,25,17,19,25,1,4,25,19,4,25,1,16,25,19,16,25,4,1,25,16,1,25,4,19,25,16,19,25,1,5,25,19,5,25,1,15,25,19,15,25,5,1,25,15,1,25,5,19,25,15,19,25,1,6,25,19,6,25,1,14,25,19,14,25,6,1,25,14,1},{40,87,7,7,1,2,3,0,3,2,4,4,1,4,4,4,2,8,5,1,5,5,4,15,1,1,16,4,4},{73,87,7,7,1,2,3,0,3,2,4,4,1,4,4,4,2,8,5,1,5,5,4,15,1,1,16,4,4},{84,87,7,7,1,2,3,0,3,2,4,4,1,4,4,4,2,8,5,1,5,5,4,15,1,1,16,4,4},{95,87,7,7,1,2,3,0,3,2,4,4,1,4,4,4,2,8,5,1,5,5,4,15,1,1,16,4,4},{106,87,7,7,1,2,3,0,3,2,4,4,1,4,4,4,2,8,5,1,5,5,4,15,1,1,16,4,4},{98,26,9,7,1,2,4,0,3,1,2,3,1,5,3,3,2,3,3,5,3,5,2,3,5,5,3,7,2,3,7,5,4,1,3,4,7,3}}
local sha={{45,26,7,7,35,36,0,3,37,4,4,38,2,4,38,5,4}}
local outer={
{"南牆",{{3,24,"Wall","Item_JadeBlock",1,1,0,0},{4,24,"Wall","Item_JadeBlock",1,1,0,0},{5,24,"Wall","Item_JadeBlock",1,1,0,0},{6,24,"Wall","Item_JadeBlock",1,1,0,0},{7,24,"Wall","Item_JadeBlock",1,1,0,0},{8,24,"Wall","Item_JadeBlock",1,1,0,0},{9,24,"Wall","Item_JadeBlock",1,1,0,0},{10,24,"Wall","Item_JadeBlock",1,1,0,0},{11,24,"Wall","Item_JadeBlock",1,1,0,0},{12,24,"Wall","Item_JadeBlock",1,1,0,0},{13,24,"Wall","Item_JadeBlock",1,1,0,0},{14,24,"Wall","Item_JadeBlock",1,1,0,0},{15,24,"Wall","Item_JadeBlock",1,1,0,0},{16,24,"Wall","Item_JadeBlock",1,1,0,0},{17,24,"Wall","Item_JadeBlock",1,1,0,0},{18,24,"Wall","Item_JadeBlock",1,1,0,0},{19,24,"Wall","Item_JadeBlock",1,1,0,0},{20,24,"Wall","Item_JadeBlock",1,1,0,0},{21,24,"Wall","Item_JadeBlock",1,1,0,0},{22,24,"Wall","Item_JadeBlock",1,1,0,0},{23,24,"Wall","Item_JadeBlock",1,1,0,0},{24,24,"Wall","Item_JadeBlock",1,1,0,0},{25,24,"Wall","Item_JadeBlock",1,1,0,0},{26,24,"Wall","Item_JadeBlock",1,1,0,0},{27,24,"Wall","Item_JadeBlock",1,1,0,0},{28,24,"Wall","Item_JadeBlock",1,1,0,0},{29,24,"Wall","Item_JadeBlock",1,1,0,0},{30,24,"Wall","Item_JadeBlock",1,1,0,0},{31,24,"Wall","Item_JadeBlock",1,1,0,0},{32,24,"Wall","Item_JadeBlock",1,1,0,0},{33,24,"Wall","Item_JadeBlock",1,1,0,0},{34,24,"Wall","Item_JadeBlock",1,1,0,0},{35,24,"Wall","Item_JadeBlock",1,1,0,0},{36,24,"Wall","Item_JadeBlock",1,1,0,0},{37,24,"Wall","Item_JadeBlock",1,1,0,0},{38,24,"Wall","Item_JadeBlock",1,1,0,0},{39,24,"Wall","Item_JadeBlock",1,1,0,0},{40,24,"Wall","Item_JadeBlock",1,1,0,0},{41,24,"Wall","Item_JadeBlock",1,1,0,0},{42,24,"Wall","Item_JadeBlock",1,1,0,0},{43,24,"Wall","Item_JadeBlock",1,1,0,0},{44,24,"Wall","Item_JadeBlock",1,1,0,0},{45,24,"Wall","Item_JadeBlock",1,1,0,0},{46,24,"Wall","Item_JadeBlock",1,1,0,0},{47,24,"Wall","Item_JadeBlock",1,1,0,0},{48,24,"Wall","Item_JadeBlock",1,1,0,0},{49,24,"Wall","Item_JadeBlock",1,1,0,0},{50,24,"Wall","Item_JadeBlock",1,1,0,0},{51,24,"Wall","Item_JadeBlock",1,1,0,0},{52,24,"Wall","Item_JadeBlock",1,1,0,0},{53,24,"Wall","Item_JadeBlock",1,1,0,0},{54,24,"Wall","Item_JadeBlock",1,1,0,0},{55,24,"Wall","Item_JadeBlock",1,1,0,0},{56,24,"Wall","Item_JadeBlock",1,1,0,0},{57,24,"Wall","Item_JadeBlock",1,1,0,0},{58,24,"Wall","Item_JadeBlock",1,1,0,0},{59,24,"Wall","Item_JadeBlock",1,1,0,0},{60,24,"Wall","Item_JadeBlock",1,1,0,0},{63,24,"Wall","Item_JadeBlock",1,1,0,0},{64,24,"Wall","Item_JadeBlock",1,1,0,0},{65,24,"Wall","Item_JadeBlock",1,1,0,0},{66,24,"Wall","Item_JadeBlock",1,1,0,0},{67,24,"Wall","Item_JadeBlock",1,1,0,0},{68,24,"Wall","Item_JadeBlock",1,1,0,0},{69,24,"Wall","Item_JadeBlock",1,1,0,0},{70,24,"Wall","Item_JadeBlock",1,1,0,0},{71,24,"Wall","Item_JadeBlock",1,1,0,0},{72,24,"Wall","Item_JadeBlock",1,1,0,0},{73,24,"Wall","Item_JadeBlock",1,1,0,0},{74,24,"Wall","Item_JadeBlock",1,1,0,0},{75,24,"Wall","Item_JadeBlock",1,1,0,0},{76,24,"Wall","Item_JadeBlock",1,1,0,0},{77,24,"Wall","Item_JadeBlock",1,1,0,0},{78,24,"Wall","Item_JadeBlock",1,1,0,0},{79,24,"Wall","Item_JadeBlock",1,1,0,0},{80,24,"Wall","Item_JadeBlock",1,1,0,0},{81,24,"Wall","Item_JadeBlock",1,1,0,0},{82,24,"Wall","Item_JadeBlock",1,1,0,0},{83,24,"Wall","Item_JadeBlock",1,1,0,0},{84,24,"Wall","Item_JadeBlock",1,1,0,0},{85,24,"Wall","Item_JadeBlock",1,1,0,0},{86,24,"Wall","Item_JadeBlock",1,1,0,0},{87,24,"Wall","Item_JadeBlock",1,1,0,0},{88,24,"Wall","Item_JadeBlock",1,1,0,0},{89,24,"Wall","Item_JadeBlock",1,1,0,0},{90,24,"Wall","Item_JadeBlock",1,1,0,0},{91,24,"Wall","Item_JadeBlock",1,1,0,0},{92,24,"Wall","Item_JadeBlock",1,1,0,0},{93,24,"Wall","Item_JadeBlock",1,1,0,0},{94,24,"Wall","Item_JadeBlock",1,1,0,0},{95,24,"Wall","Item_JadeBlock",1,1,0,0},{96,24,"Wall","Item_JadeBlock",1,1,0,0},{97,24,"Wall","Item_JadeBlock",1,1,0,0},{98,24,"Wall","Item_JadeBlock",1,1,0,0},{99,24,"Wall","Item_JadeBlock",1,1,0,0},{100,24,"Wall","Item_JadeBlock",1,1,0,0},{101,24,"Wall","Item_JadeBlock",1,1,0,0},{102,24,"Wall","Item_JadeBlock",1,1,0,0},{103,24,"Wall","Item_JadeBlock",1,1,0,0},{104,24,"Wall","Item_JadeBlock",1,1,0,0},{105,24,"Wall","Item_JadeBlock",1,1,0,0},{106,24,"Wall","Item_JadeBlock",1,1,0,0},{107,24,"Wall","Item_JadeBlock",1,1,0,0},{108,24,"Wall","Item_JadeBlock",1,1,0,0},{109,24,"Wall","Item_JadeBlock",1,1,0,0},{110,24,"Wall","Item_JadeBlock",1,1,0,0},{111,24,"Wall","Item_JadeBlock",1,1,0,0},{112,24,"Wall","Item_JadeBlock",1,1,0,0},{113,24,"Wall","Item_JadeBlock",1,1,0,0},{114,24,"Wall","Item_JadeBlock",1,1,0,0},{115,24,"Wall","Item_JadeBlock",1,1,0,0},{116,24,"Wall","Item_JadeBlock",1,1,0,0},{117,24,"Wall","Item_JadeBlock",1,1,0,0},{118,24,"Wall","Item_JadeBlock",1,1,0,0},{119,24,"Wall","Item_JadeBlock",1,1,0,0}}},
{"北牆",{{3,121,"Wall","Item_JadeBlock",1,1,0,0},{4,121,"Wall","Item_JadeBlock",1,1,0,0},{5,121,"Wall","Item_JadeBlock",1,1,0,0},{6,121,"Wall","Item_JadeBlock",1,1,0,0},{7,121,"Wall","Item_JadeBlock",1,1,0,0},{8,121,"Wall","Item_JadeBlock",1,1,0,0},{9,121,"Wall","Item_JadeBlock",1,1,0,0},{10,121,"Wall","Item_JadeBlock",1,1,0,0},{11,121,"Wall","Item_JadeBlock",1,1,0,0},{12,121,"Wall","Item_JadeBlock",1,1,0,0},{13,121,"Wall","Item_JadeBlock",1,1,0,0},{14,121,"Wall","Item_JadeBlock",1,1,0,0},{15,121,"Wall","Item_JadeBlock",1,1,0,0},{16,121,"Wall","Item_JadeBlock",1,1,0,0},{17,121,"Wall","Item_JadeBlock",1,1,0,0},{18,121,"Wall","Item_JadeBlock",1,1,0,0},{19,121,"Wall","Item_JadeBlock",1,1,0,0},{20,121,"Wall","Item_JadeBlock",1,1,0,0},{21,121,"Wall","Item_JadeBlock",1,1,0,0},{22,121,"Wall","Item_JadeBlock",1,1,0,0},{23,121,"Wall","Item_JadeBlock",1,1,0,0},{24,121,"Wall","Item_JadeBlock",1,1,0,0},{25,121,"Wall","Item_JadeBlock",1,1,0,0},{26,121,"Wall","Item_JadeBlock",1,1,0,0},{27,121,"Wall","Item_JadeBlock",1,1,0,0},{28,121,"Wall","Item_JadeBlock",1,1,0,0},{29,121,"Wall","Item_JadeBlock",1,1,0,0},{30,121,"Wall","Item_JadeBlock",1,1,0,0},{31,121,"Wall","Item_JadeBlock",1,1,0,0},{32,121,"Wall","Item_JadeBlock",1,1,0,0},{33,121,"Wall","Item_JadeBlock",1,1,0,0},{34,121,"Wall","Item_JadeBlock",1,1,0,0},{35,121,"Wall","Item_JadeBlock",1,1,0,0},{36,121,"Wall","Item_JadeBlock",1,1,0,0},{37,121,"Wall","Item_JadeBlock",1,1,0,0},{38,121,"Wall","Item_JadeBlock",1,1,0,0},{39,121,"Wall","Item_JadeBlock",1,1,0,0},{40,121,"Wall","Item_JadeBlock",1,1,0,0},{41,121,"Wall","Item_JadeBlock",1,1,0,0},{42,121,"Wall","Item_JadeBlock",1,1,0,0},{43,121,"Wall","Item_JadeBlock",1,1,0,0},{44,121,"Wall","Item_JadeBlock",1,1,0,0},{45,121,"Wall","Item_JadeBlock",1,1,0,0},{46,121,"Wall","Item_JadeBlock",1,1,0,0},{47,121,"Wall","Item_JadeBlock",1,1,0,0},{48,121,"Wall","Item_JadeBlock",1,1,0,0},{49,121,"Wall","Item_JadeBlock",1,1,0,0},{50,121,"Wall","Item_JadeBlock",1,1,0,0},{51,121,"Wall","Item_JadeBlock",1,1,0,0},{52,121,"Wall","Item_JadeBlock",1,1,0,0},{53,121,"Wall","Item_JadeBlock",1,1,0,0},{54,121,"Wall","Item_JadeBlock",1,1,0,0},{55,121,"Wall","Item_JadeBlock",1,1,0,0},{56,121,"Wall","Item_JadeBlock",1,1,0,0},{57,121,"Wall","Item_JadeBlock",1,1,0,0},{58,121,"Wall","Item_JadeBlock",1,1,0,0},{59,121,"Wall","Item_JadeBlock",1,1,0,0},{60,121,"Wall","Item_JadeBlock",1,1,0,0},{61,121,"Wall","Item_JadeBlock",1,1,0,0},{62,121,"Wall","Item_JadeBlock",1,1,0,0},{63,121,"Wall","Item_JadeBlock",1,1,0,0},{64,121,"Wall","Item_JadeBlock",1,1,0,0},{65,121,"Wall","Item_JadeBlock",1,1,0,0},{66,121,"Wall","Item_JadeBlock",1,1,0,0},{67,121,"Wall","Item_JadeBlock",1,1,0,0},{68,121,"Wall","Item_JadeBlock",1,1,0,0},{69,121,"Wall","Item_JadeBlock",1,1,0,0},{70,121,"Wall","Item_JadeBlock",1,1,0,0},{71,121,"Wall","Item_JadeBlock",1,1,0,0},{72,121,"Wall","Item_JadeBlock",1,1,0,0},{73,121,"Wall","Item_JadeBlock",1,1,0,0},{74,121,"Wall","Item_JadeBlock",1,1,0,0},{75,121,"Wall","Item_JadeBlock",1,1,0,0},{76,121,"Wall","Item_JadeBlock",1,1,0,0},{77,121,"Wall","Item_JadeBlock",1,1,0,0},{78,121,"Wall","Item_JadeBlock",1,1,0,0},{79,121,"Wall","Item_JadeBlock",1,1,0,0},{80,121,"Wall","Item_JadeBlock",1,1,0,0},{81,121,"Wall","Item_JadeBlock",1,1,0,0},{82,121,"Wall","Item_JadeBlock",1,1,0,0},{83,121,"Wall","Item_JadeBlock",1,1,0,0},{84,121,"Wall","Item_JadeBlock",1,1,0,0},{85,121,"Wall","Item_JadeBlock",1,1,0,0},{86,121,"Wall","Item_JadeBlock",1,1,0,0},{87,121,"Wall","Item_JadeBlock",1,1,0,0},{88,121,"Wall","Item_JadeBlock",1,1,0,0},{89,121,"Wall","Item_JadeBlock",1,1,0,0},{90,121,"Wall","Item_JadeBlock",1,1,0,0},{91,121,"Wall","Item_JadeBlock",1,1,0,0},{92,121,"Wall","Item_JadeBlock",1,1,0,0},{93,121,"Wall","Item_JadeBlock",1,1,0,0},{94,121,"Wall","Item_JadeBlock",1,1,0,0},{95,121,"Wall","Item_JadeBlock",1,1,0,0},{96,121,"Wall","Item_JadeBlock",1,1,0,0},{97,121,"Wall","Item_JadeBlock",1,1,0,0},{98,121,"Wall","Item_JadeBlock",1,1,0,0},{99,121,"Wall","Item_JadeBlock",1,1,0,0},{100,121,"Wall","Item_JadeBlock",1,1,0,0},{101,121,"Wall","Item_JadeBlock",1,1,0,0},{102,121,"Wall","Item_JadeBlock",1,1,0,0},{103,121,"Wall","Item_JadeBlock",1,1,0,0},{104,121,"Wall","Item_JadeBlock",1,1,0,0},{105,121,"Wall","Item_JadeBlock",1,1,0,0},{106,121,"Wall","Item_JadeBlock",1,1,0,0},{107,121,"Wall","Item_JadeBlock",1,1,0,0},{108,121,"Wall","Item_JadeBlock",1,1,0,0},{109,121,"Wall","Item_JadeBlock",1,1,0,0},{110,121,"Wall","Item_JadeBlock",1,1,0,0},{111,121,"Wall","Item_JadeBlock",1,1,0,0},{112,121,"Wall","Item_JadeBlock",1,1,0,0},{113,121,"Wall","Item_JadeBlock",1,1,0,0},{114,121,"Wall","Item_JadeBlock",1,1,0,0},{115,121,"Wall","Item_JadeBlock",1,1,0,0},{116,121,"Wall","Item_JadeBlock",1,1,0,0},{117,121,"Wall","Item_JadeBlock",1,1,0,0},{118,121,"Wall","Item_JadeBlock",1,1,0,0},{119,121,"Wall","Item_JadeBlock",1,1,0,0}}},
{"西牆",{{3,25,"Wall","Item_JadeBlock",1,1,0,0},{3,26,"Wall","Item_JadeBlock",1,1,0,0},{3,27,"Wall","Item_JadeBlock",1,1,0,0},{3,28,"Wall","Item_JadeBlock",1,1,0,0},{3,29,"Wall","Item_JadeBlock",1,1,0,0},{3,30,"Wall","Item_JadeBlock",1,1,0,0},{3,31,"Wall","Item_JadeBlock",1,1,0,0},{3,32,"Wall","Item_JadeBlock",1,1,0,0},{3,33,"Wall","Item_JadeBlock",1,1,0,0},{3,34,"Wall","Item_JadeBlock",1,1,0,0},{3,35,"Wall","Item_JadeBlock",1,1,0,0},{3,36,"Wall","Item_JadeBlock",1,1,0,0},{3,37,"Wall","Item_JadeBlock",1,1,0,0},{3,38,"Wall","Item_JadeBlock",1,1,0,0},{3,39,"Wall","Item_JadeBlock",1,1,0,0},{3,40,"Wall","Item_JadeBlock",1,1,0,0},{3,41,"Wall","Item_JadeBlock",1,1,0,0},{3,42,"Wall","Item_JadeBlock",1,1,0,0},{3,43,"Wall","Item_JadeBlock",1,1,0,0},{3,44,"Wall","Item_JadeBlock",1,1,0,0},{3,45,"Wall","Item_JadeBlock",1,1,0,0},{3,46,"Wall","Item_JadeBlock",1,1,0,0},{3,47,"Wall","Item_JadeBlock",1,1,0,0},{3,48,"Wall","Item_JadeBlock",1,1,0,0},{3,49,"Wall","Item_JadeBlock",1,1,0,0},{3,50,"Wall","Item_JadeBlock",1,1,0,0},{3,51,"Wall","Item_JadeBlock",1,1,0,0},{3,52,"Wall","Item_JadeBlock",1,1,0,0},{3,53,"Wall","Item_JadeBlock",1,1,0,0},{3,54,"Wall","Item_JadeBlock",1,1,0,0},{3,55,"Wall","Item_JadeBlock",1,1,0,0},{3,56,"Wall","Item_JadeBlock",1,1,0,0},{3,57,"Wall","Item_JadeBlock",1,1,0,0},{3,58,"Wall","Item_JadeBlock",1,1,0,0},{3,59,"Wall","Item_JadeBlock",1,1,0,0},{3,60,"Wall","Item_JadeBlock",1,1,0,0},{3,61,"Wall","Item_JadeBlock",1,1,0,0},{3,62,"Wall","Item_JadeBlock",1,1,0,0},{3,63,"Wall","Item_JadeBlock",1,1,0,0},{3,64,"Wall","Item_JadeBlock",1,1,0,0},{3,65,"Wall","Item_JadeBlock",1,1,0,0},{3,66,"Wall","Item_JadeBlock",1,1,0,0},{3,67,"Door","Item_JadeBlock",1,1,0,0},{3,68,"Wall","Item_JadeBlock",1,1,0,0},{3,69,"Wall","Item_JadeBlock",1,1,0,0},{3,70,"Wall","Item_JadeBlock",1,1,0,0},{3,71,"Wall","Item_JadeBlock",1,1,0,0},{3,72,"Wall","Item_JadeBlock",1,1,0,0},{3,73,"Wall","Item_JadeBlock",1,1,0,0},{3,74,"Wall","Item_JadeBlock",1,1,0,0},{3,75,"Wall","Item_JadeBlock",1,1,0,0},{3,76,"Wall","Item_JadeBlock",1,1,0,0},{3,77,"Wall","Item_JadeBlock",1,1,0,0},{3,78,"Wall","Item_JadeBlock",1,1,0,0},{3,79,"Wall","Item_JadeBlock",1,1,0,0},{3,80,"Wall","Item_JadeBlock",1,1,0,0},{3,81,"Wall","Item_JadeBlock",1,1,0,0},{3,82,"Wall","Item_JadeBlock",1,1,0,0},{3,83,"Wall","Item_JadeBlock",1,1,0,0},{3,84,"Wall","Item_JadeBlock",1,1,0,0},{3,85,"Wall","Item_JadeBlock",1,1,0,0},{3,86,"Wall","Item_JadeBlock",1,1,0,0},{3,87,"Wall","Item_JadeBlock",1,1,0,0},{3,88,"Wall","Item_JadeBlock",1,1,0,0},{3,89,"Wall","Item_JadeBlock",1,1,0,0},{3,90,"Wall","Item_JadeBlock",1,1,0,0},{3,91,"Wall","Item_JadeBlock",1,1,0,0},{3,92,"Wall","Item_JadeBlock",1,1,0,0},{3,93,"Wall","Item_JadeBlock",1,1,0,0},{3,94,"Wall","Item_JadeBlock",1,1,0,0},{3,95,"Wall","Item_JadeBlock",1,1,0,0},{3,96,"Wall","Item_JadeBlock",1,1,0,0},{3,97,"Wall","Item_JadeBlock",1,1,0,0},{3,98,"Wall","Item_JadeBlock",1,1,0,0},{3,99,"Wall","Item_JadeBlock",1,1,0,0},{3,100,"Wall","Item_JadeBlock",1,1,0,0},{3,101,"Wall","Item_JadeBlock",1,1,0,0},{3,102,"Wall","Item_JadeBlock",1,1,0,0},{3,103,"Wall","Item_JadeBlock",1,1,0,0},{3,104,"Wall","Item_JadeBlock",1,1,0,0},{3,105,"Wall","Item_JadeBlock",1,1,0,0},{3,106,"Wall","Item_JadeBlock",1,1,0,0},{3,107,"Wall","Item_JadeBlock",1,1,0,0},{3,108,"Wall","Item_JadeBlock",1,1,0,0},{3,109,"Wall","Item_JadeBlock",1,1,0,0},{3,110,"Wall","Item_JadeBlock",1,1,0,0},{3,111,"Wall","Item_JadeBlock",1,1,0,0},{3,112,"Wall","Item_JadeBlock",1,1,0,0},{3,113,"Wall","Item_JadeBlock",1,1,0,0},{3,114,"Wall","Item_JadeBlock",1,1,0,0},{3,115,"Wall","Item_JadeBlock",1,1,0,0},{3,116,"Wall","Item_JadeBlock",1,1,0,0},{3,117,"Wall","Item_JadeBlock",1,1,0,0},{3,118,"Wall","Item_JadeBlock",1,1,0,0},{3,119,"Wall","Item_JadeBlock",1,1,0,0},{3,120,"Wall","Item_JadeBlock",1,1,0,0}}},
{"東牆",{{119,25,"Wall","Item_JadeBlock",1,1,0,0},{119,26,"Wall","Item_JadeBlock",1,1,0,0},{119,27,"Wall","Item_JadeBlock",1,1,0,0},{119,28,"Wall","Item_JadeBlock",1,1,0,0},{119,29,"Wall","Item_JadeBlock",1,1,0,0},{119,30,"Wall","Item_JadeBlock",1,1,0,0},{119,31,"Wall","Item_JadeBlock",1,1,0,0},{119,32,"Wall","Item_JadeBlock",1,1,0,0},{119,33,"Wall","Item_JadeBlock",1,1,0,0},{119,34,"Wall","Item_JadeBlock",1,1,0,0},{119,35,"Wall","Item_JadeBlock",1,1,0,0},{119,36,"Wall","Item_JadeBlock",1,1,0,0},{119,37,"Wall","Item_JadeBlock",1,1,0,0},{119,38,"Wall","Item_JadeBlock",1,1,0,0},{119,39,"Wall","Item_JadeBlock",1,1,0,0},{119,40,"Wall","Item_JadeBlock",1,1,0,0},{119,41,"Wall","Item_JadeBlock",1,1,0,0},{119,42,"Wall","Item_JadeBlock",1,1,0,0},{119,43,"Wall","Item_JadeBlock",1,1,0,0},{119,44,"Wall","Item_JadeBlock",1,1,0,0},{119,45,"Wall","Item_JadeBlock",1,1,0,0},{119,46,"Wall","Item_JadeBlock",1,1,0,0},{119,47,"Wall","Item_JadeBlock",1,1,0,0},{119,48,"Wall","Item_JadeBlock",1,1,0,0},{119,49,"Wall","Item_JadeBlock",1,1,0,0},{119,50,"Wall","Item_JadeBlock",1,1,0,0},{119,51,"Wall","Item_JadeBlock",1,1,0,0},{119,52,"Wall","Item_JadeBlock",1,1,0,0},{119,53,"Wall","Item_JadeBlock",1,1,0,0},{119,54,"Wall","Item_JadeBlock",1,1,0,0},{119,55,"Wall","Item_JadeBlock",1,1,0,0},{119,56,"Wall","Item_JadeBlock",1,1,0,0},{119,57,"Wall","Item_JadeBlock",1,1,0,0},{119,58,"Wall","Item_JadeBlock",1,1,0,0},{119,59,"Wall","Item_JadeBlock",1,1,0,0},{119,60,"Wall","Item_JadeBlock",1,1,0,0},{119,61,"Wall","Item_JadeBlock",1,1,0,0},{119,62,"Wall","Item_JadeBlock",1,1,0,0},{119,63,"Wall","Item_JadeBlock",1,1,0,0},{119,64,"Wall","Item_JadeBlock",1,1,0,0},{119,65,"Wall","Item_JadeBlock",1,1,0,0},{119,66,"Wall","Item_JadeBlock",1,1,0,0},{119,67,"Door","Item_JadeBlock",1,1,0,0},{119,68,"Wall","Item_JadeBlock",1,1,0,0},{119,69,"Wall","Item_JadeBlock",1,1,0,0},{119,70,"Wall","Item_JadeBlock",1,1,0,0},{119,71,"Wall","Item_JadeBlock",1,1,0,0},{119,72,"Wall","Item_JadeBlock",1,1,0,0},{119,73,"Wall","Item_JadeBlock",1,1,0,0},{119,74,"Wall","Item_JadeBlock",1,1,0,0},{119,75,"Wall","Item_JadeBlock",1,1,0,0},{119,76,"Wall","Item_JadeBlock",1,1,0,0},{119,77,"Wall","Item_JadeBlock",1,1,0,0},{119,78,"Wall","Item_JadeBlock",1,1,0,0},{119,79,"Wall","Item_JadeBlock",1,1,0,0},{119,80,"Wall","Item_JadeBlock",1,1,0,0},{119,81,"Wall","Item_JadeBlock",1,1,0,0},{119,82,"Wall","Item_JadeBlock",1,1,0,0},{119,83,"Wall","Item_JadeBlock",1,1,0,0},{119,84,"Wall","Item_JadeBlock",1,1,0,0},{119,85,"Wall","Item_JadeBlock",1,1,0,0},{119,86,"Wall","Item_JadeBlock",1,1,0,0},{119,87,"Wall","Item_JadeBlock",1,1,0,0},{119,88,"Wall","Item_JadeBlock",1,1,0,0},{119,89,"Wall","Item_JadeBlock",1,1,0,0},{119,90,"Wall","Item_JadeBlock",1,1,0,0},{119,91,"Wall","Item_JadeBlock",1,1,0,0},{119,92,"Wall","Item_JadeBlock",1,1,0,0},{119,93,"Wall","Item_JadeBlock",1,1,0,0},{119,94,"Wall","Item_JadeBlock",1,1,0,0},{119,95,"Wall","Item_JadeBlock",1,1,0,0},{119,96,"Wall","Item_JadeBlock",1,1,0,0},{119,97,"Wall","Item_JadeBlock",1,1,0,0},{119,98,"Wall","Item_JadeBlock",1,1,0,0},{119,99,"Wall","Item_JadeBlock",1,1,0,0},{119,100,"Wall","Item_JadeBlock",1,1,0,0},{119,101,"Wall","Item_JadeBlock",1,1,0,0},{119,102,"Wall","Item_JadeBlock",1,1,0,0},{119,103,"Wall","Item_JadeBlock",1,1,0,0},{119,104,"Wall","Item_JadeBlock",1,1,0,0},{119,105,"Wall","Item_JadeBlock",1,1,0,0},{119,106,"Wall","Item_JadeBlock",1,1,0,0},{119,107,"Wall","Item_JadeBlock",1,1,0,0},{119,108,"Wall","Item_JadeBlock",1,1,0,0},{119,109,"Wall","Item_JadeBlock",1,1,0,0},{119,110,"Wall","Item_JadeBlock",1,1,0,0},{119,111,"Wall","Item_JadeBlock",1,1,0,0},{119,112,"Wall","Item_JadeBlock",1,1,0,0},{119,113,"Wall","Item_JadeBlock",1,1,0,0},{119,114,"Wall","Item_JadeBlock",1,1,0,0},{119,115,"Wall","Item_JadeBlock",1,1,0,0},{119,116,"Wall","Item_JadeBlock",1,1,0,0},{119,117,"Wall","Item_JadeBlock",1,1,0,0},{119,118,"Wall","Item_JadeBlock",1,1,0,0},{119,119,"Wall","Item_JadeBlock",1,1,0,0},{119,120,"Wall","Item_JadeBlock",1,1,0,0}}},
{"山門",{{61,22,"Build_TheBigGate","Item_JadeBlock",10,8,4,6}}},
{"儀仗",{{56,17,"Building_StoneLion","Item_JadeBlock",1,1,0,0},{56,27,"Building_StoneLion","Item_JadeBlock",1,1,0,0},{56,4,"StreetLight","Item_JadeBlock",1,1,0,0},{56,9,"StreetLight","Item_JadeBlock",1,1,0,0},{56,14,"StreetLight","Item_JadeBlock",1,1,0,0},{56,22,"StreetLight","Item_JadeBlock",1,1,0,0},{67,17,"Building_StoneLion","Item_JadeBlock",1,1,0,0},{67,27,"Building_StoneLion","Item_JadeBlock",1,1,0,0},{67,4,"StreetLight","Item_JadeBlock",1,1,0,0},{67,9,"StreetLight","Item_JadeBlock",1,1,0,0},{67,14,"StreetLight","Item_JadeBlock",1,1,0,0},{67,22,"StreetLight","Item_JadeBlock",1,1,0,0},{7,46,"StreetLight","Item_JadeBlock",1,1,0,0},{7,66,"StreetLight","Item_JadeBlock",1,1,0,0},{7,82,"StreetLight","Item_JadeBlock",1,1,0,0},{7,95,"StreetLight","Item_JadeBlock",1,1,0,0},{115,46,"StreetLight","Item_JadeBlock",1,1,0,0},{115,66,"StreetLight","Item_JadeBlock",1,1,0,0},{115,82,"StreetLight","Item_JadeBlock",1,1,0,0},{115,95,"StreetLight","Item_JadeBlock",1,1,0,0}}},
{"琴棋庭",{{88,47,"StreetLight","Item_JadeBlock",1,1,0,0},{88,53,"StreetLight","Item_JadeBlock",1,1,0,0},{89,48,"GoTable","Item_DarksteelBlock",3,1,1,0},{89,51,"GuzhengTable","Item_DarksteelBlock",3,1,1,0},{98,47,"StreetLight","Item_JadeBlock",1,1,0,0},{98,53,"StreetLight","Item_JadeBlock",1,1,0,0},{97,48,"GoTable","Item_DarksteelBlock",3,1,1,0},{97,51,"GuzhengTable","Item_DarksteelBlock",3,1,1,0},{87,50,"CageShelf","Item_DarksteelBlock",2,2,1,1},{99,50,"CageShelf","Item_DarksteelBlock",2,2,1,1}}},
{"護山劍陣",{{62,27,"Building_BigSwordPillar","Item_DarksteelBlock",4,3,2,1}}},
}

local candidate="五行八卦"
local function num(x) local v=x+0 assert(type(v)=="number" and v==math.floor(v)) return v end
local function home(m)
 local f=GameMain:GetMod("TWJ_Founders",true)
 local a=m.Things:GetPlayerActiveNpcs()
 for i=0,num(a.Count)-1 do if f:Identifies(a[i],76018202) then return true end end
 return false
end
local function key(c,x,y)
 if x<1 or y<1 or x>=c.n-1 or y>=c.n-1 then return nil end
 local k=num(c.g:P2Key(x,y))
 assert(c.g:KeyVaild(k))
 local p=c.g:Key2P(k)
 assert(num(p[0])==x and num(p[1])==y)
 return k
end
local function at(c,k,ty) return c.map.Things:GetThingAtGrid(k,ty) end
local function virtual(c,k)
 local a=c.map.Things:GetVirtualBuildings(k)
 return a and num(a.Count)>0
end
local function inside(j,x,y,r)
 return x>=j.x-r and x<=j.u+r and y>=j.y-r and y<=j.v+r
end
local function job(label,group)
 return {label=label,group=group,cells={},seen={},parts={},x=99999,y=99999,u=-1,v=-1}
end
local function cell(c,j,x,y,pool,leaveGrass)
 local k=assert(key(c,x,y))
 if not j.seen[k] then
  j.seen[k]=true
  j.cells[#j.cells+1]={k=k,x=x,y=y,pool=pool,leave=leaveGrass}
  j.x=math.min(j.x,x) j.y=math.min(j.y,y) j.u=math.max(j.u,x) j.v=math.max(j.v,y)
 end
 return k
end
local function reserve(c,j)
 for _,a in ipairs(j.cells) do c.res[a.k]=true end
end
local function layouts(c)
 local o=c.o
 local D=X.g_emThingDir
 local dirs={D.Up,D.Right,D.Down,D.Left}
 local function room(r,i)
  local x,y,w,h,wall,door,dx,dy=(table.unpack or unpack)(r,1,8)
  x=x+o y=y+o
  local j=job(i==30 and "太和正殿" or "院"..i,"rooms")
  j.hall=i==30
  j.rx,j.ry,j.rw,j.rh=x,y,w,h -- door apron stays in j.cells but outside the room
  local function add(t,u,v)
   local a=defs[t]
   j.parts[#j.parts+1]={cell(c,j,x+u,y+v),a[1],a[2],dirs[a[3]]}
  end
  local d=defs[door][3]
  cell(c,j,x+dx+(d==2 and 1 or d==4 and -1 or 0),y+dy+(d==1 and 1 or d==3 and -1 or 0))
  for u=0,w-1 do for v=0,h-1 do
   local plot=cell(c,j,x+u,y+v,i==37 and math.abs(u-6)<=1 and math.abs(v-6)<=1)
   if c.transplant then j.cells[#j.cells].interior31=u>0 and u<w-1 and v>0 and v<h-1 end
   if c.wild27 and j.hall then c.hallGrid[plot]=true end
   if u==dx and v==dy then add(door,u,v)
   elseif u==0 or v==0 or u==w-1 or v==h-1 then add(wall,u,v) end
  end end
  for n=9,#r,3 do add(r[n],r[n+1],r[n+2]) end
  reserve(c,j)
  if i~=50 and (c.scope=="all" or c.scope=="rooms" or c.scope=="grounds" or (c.scope=="hall" and i==30) or (c.scope=="trial" and i==15)) then
   c.fixed[#c.fixed+1]=j
  end
 end
 for i,r in ipairs(rooms) do room(r,i>42 and i+1 or i) end
 room(sha[1],50)
 for _,group in ipairs(outer) do
  local j=job(group[1],"outer")
  for _,r in ipairs(group[2]) do
   local x,y,name,stuff,w,h,dx,dy=(table.unpack or unpack)(r)
   x=x+o y=y+o
   for a=x-dx,x-dx+w-1 do for b=y-dy,y-dy+h-1 do cell(c,j,a,b) end end
   j.parts[#j.parts+1]={assert(key(c,x,y)),name,stuff,D.Down}
   if name=="Build_TheBigGate" or name=="Building_BigSwordPillar" then j.unique=name end
  end
  reserve(c,j)
  if c.scope=="all" or c.scope=="grounds" or c.scope=="outer" then c.fixed[#c.fixed+1]=j end
 end
 for x=58,65 do for y=32,40 do c.res[key(c,o+x,o+y)]=true end end
end
local function danger(c)
 c.threats={}
 local l=assert(c.map.Things.m_lisNpcs)
 for i=0,num(l.Count)-1 do
  local a=l[i]
  if a and a.IsValid then
   assert(type(a.IsEnemyThing)=="boolean" and type(a.IsBoss)=="boolean" and type(a.IsEliteEnemy)=="boolean")
  end
  if a and a.IsValid and (a.IsEnemyThing or a.IsBoss or a.IsEliteEnemy) then
   local k=num(a.Key)
   if c.g:KeyVaild(k) then
    local p=c.g:Key2P(k)
    c.threats[#c.threats+1]={num(p[0]),num(p[1]),a=a,k=k}
   end
  end
 end
end
local function unsafe(c,j)
 for _,p in ipairs(c.threats) do if inside(j,p[1],p[2],8) then return true end end
end
local function locked(a)
 return a.LockSelf or (a.Lock and a.Lock.IsLocked) or (a.CMDLock and a.CMDLock.IsLocked)
end
local trees={TreePoplar=true,TreePine=true}
-- The game implements mountains and ore veins as PlantThing. Never remove by type alone.
local plainRock={RockBrown=true,RockGray=true,LittleRock=true}
local mineral={RockMarble=true,RockJade=true,RockCinnabar=true,IronOre=true,CopperOre=true,
 SilverOre=true,RockLing=true,Darksteel=true,LingStone=true}
local ground={Soil=true,Soil_Sand=true,StoneLand=true,FertileSoil=true,SandLand=true,Sand=true,StoneSnow=true}
-- LittleRock overrides the Kind inherited from RockBase in Plant_Wild.xml.
local function matches(a,key)
 local kinds=X.g_emPlantKind
 return kinds and kinds[key]~=nil and a.def.Plant and a.def.Plant.Kind==kinds[key]
end
local function rockKind(a)
 local n=a.def.Name
 return plainRock[n] and matches(a,n=="LittleRock" and "LowPlant" or "Mine")
end
local wild={Dandelion=true,Flower1=true,Flower2=true,Flower3=true,Flower4=true,Flower5=true,
 ShiChe=true,Raspberry=true}
-- Only explicitly named species. Giant ginkgo and cultivated plants remain protected.
local garden={Healroot="LowPlant",TreeGinkgo="HighPlant",TreePine_Big="HighPlant"}
local function gardenArea(k)
 local mgr=assert(X.AreaMgr.Instance)
 return mgr:CheckArea(k,"Plant") or mgr:CheckArea(k,"DisciplePlant")
     or mgr:CheckArea(k,"LingPlant") or mgr:CheckArea(k,"Room")
end
local function gardenBlock(k)
 local ok,area=pcall(gardenArea,k)
 if not ok then return "種植區未核實" end
 if area then return "種植區或房間" end
end
local function onOpenPlot29(k)
 if gardenArea(k) then return false end
 local m=X.AreaMgr.Instance
 return not m:CheckArea(k,"Breeding") and not m:CheckArea(k,"Storage")
end
local function openPlot29(k)
 local ok,v=pcall(onOpenPlot29,k)
 return ok and v
end
local function rockCheck(c,h,a,t)
 local loose=c.transplant and t.Name=="LingSoil" and a.def.Name=="LittleRock"
  and openPlot29(num(a.Key)) and not a.bLingPlant and not a.InYunYang and not a.areaLingPlant and not a.GlowPlant
 if t.IsWater or num(t.IsFloor)~=0 or not (ground[t.Name] or loose) or h.pool then return "保護地表" end
 if not rockKind(a) then return "岩種未核實" end
 if a.AtRoom or a.IsPlayerThing~=false or num(a.Count)~=1 then return "房間或受保護岩石" end
 if a.def.Name~="LittleRock" then
  for x=h.x-1,h.x+1 do for y=h.y-1,h.y+1 do
   local k=key(c,x,y)
   if not k or virtual(c,k) or at(c,k,c.T.Building) then return "鄰接建築" end
  end end
 end
end
local function classify(a,T,allowRock,transplant)
 if not a.IsValid or locked(a) then return nil,"使用中" end
 if a.ThingType==T.Item then
  if a.def.Name=="Item_TWJ_Coffer" then return nil,"寶庫" end
  if a.IsFaBao or a.IsMiBao or a.IsGodFabao or a.IsFabaoEmbryo or num(a.EquipByWho)>0 or
     num(a.InWhoseBag)>0 or num(a.InWhoseHand)>0 or num(a.IsLockInBag)>0 or
     num(a.Count)<=0 or num(a.FreeCount)~=num(a.Count) then return nil,"保護物品" end
  return "item"
 end
 if a.ThingType==T.Plant then
  if a.bLingPlant or a.InYunYang or a.areaLingPlant or a.GlowPlant or a.IsPlayerThing then return nil,"保護植物" end
  local n=a.def.Name
  if n=="Grass" or n=="LongGrass" then return "grass" end
  if trees[n] then return "tree" end
  -- Only full survey/build checks may propose moving additional named plants.
  if transplant and garden[n] then
   if a.IsPlayerThing~=false or a.AtRoom or num(a.Count)~=1 or not matches(a,garden[n]) then
    return nil,"移植未核實"
   end
   local why=gardenBlock(num(a.Key))
   if why then return nil,why end
   return "tree"
  end
  if transplant and (wild[n] or n=="TreePear") then
   if a.AtRoom or a.IsPlayerThing~=false or num(a.Count)~=1 then return nil,"移植未核實" end
   if not matches(a,n=="TreePear" and "HighPlant" or "LowPlant") then return nil,"植物類別未核實" end
   return "tree"
  end
  if plainRock[n] then
   if allowRock then return "rock" end
   return nil,"普通山岩"
  end
  if mineral[n] then return nil,"保護礦脈" end
  return nil,"其他植物或礦石"
 end
 if a.ThingType==T.Npc then return nil,"人物動物" end
 return nil,"建築或其他物件"
end
local function free(c,k,x,y,kind,care)
 if not k or c.res[k] or c.taken[k] or c.proposed[k] then return false end
 for _,p in ipairs(c.threats) do if math.abs(x-p[1])<=8 and math.abs(y-p[2])<=8 then return false end end
 local t=c.map.Terrain:GetTerrain(k)
 if not t or t.IsWater~=false or num(t.IsFloor)~=0 or not c.map:CheckGridWalkAble(k,c.strict) or virtual(c,k) then return false end
 if kind=="tree" and (not (t.Fertility+0>0) or (c.transplant and not ground[t.Name])) then return false end
 local a=c.map.Things:GetThingsAtGrid(k)
 if a and num(a.Count)>0 then return false end
 for _,ty in ipairs(c.types) do if at(c,k,ty) then return false end end
 if care then
  local fertility=t.Fertility+0
  if not (fertility>=0.6 and fertility<=2) or gardenBlock(k) then return false end
 end
 return true
end
-- Never relocate or consume searchable objects. Only leave them on unbuilt room cells.
local function box31(n)
 return n=="Box_Cargo" or n=="Box_Corpse"
end
local function leave31(c,a,k)
 if not a or not a.IsValid or a.ThingType~=c.T.Plant or locked(a) or num(a.Key)~=k
   or a.bLingPlant or a.InYunYang or a.areaLingPlant or a.GlowPlant or a.AtRoom then return false end
 local n=a.def.Name
 if box31(n) then
  if not matches(a,"Object") or num(a.Count)~=1 then return false end
 elseif (n~="Grass" and n~="LongGrass") or not a.IsPlayerThing then return false end
 return openPlot29(k)
end
local function loose38(c,a,k)
 return c.transplant and a and a.ThingType==c.T.Item and num(a.Key)==k and classify(a,c.T,false)== "item"
end
local function omit38(c,k)
 if c.yard38 and c.yard38.by[k] and c.yard38.by[k].waste then return false end
 return leave31(c,at(c,k,c.T.Plant),k) or loose38(c,at(c,k,c.T.Item),k)
end
local function fit31(c,j)
 local parts,occupied={},{}
 j.omit31=0
 for _,part in ipairs(j.parts) do
  local k=part[1]
  if part[2]=="Building_SmallVase" and not at(c,k,c.T.Building) and omit38(c,k) then
   j.omit31=j.omit31+1
  else
   parts[#parts+1]=part
   occupied[k]=true
  end
 end
 j.parts=parts
 for _,h in ipairs(j.cells) do h.spare31=h.interior31 and not h.pool and not occupied[h.k] end
end
-- Rigid translation keeps doors, walls and furniture together. Never claim a neighbour's footprint.
local function shift31(c,j,dx,dy)
 if math.abs(dx)>=j.u-j.x or math.abs(dy)>=j.v-j.y then return end
 local q=job(j.label,j.group)
 q.hall=j.hall
 local keys={}
 for _,h in ipairs(j.cells) do
  local x,y=h.x+dx,h.y+dy
  local k=key(c,x,y)
  if not k or c.taken[k] then return end
  if not j.seen[k] and (c.res[k] or not openPlot29(k) or not free(c,k,x,y,"room")) then return end
  keys[h.k]=cell(c,q,x,y,h.pool,h.leave)
  q.cells[#q.cells].interior31=h.interior31
 end
 for _,a in ipairs(j.full31) do q.parts[#q.parts+1]={keys[a[1]],a[2],a[3],a[4]} end
 q.delta31=dx..","..dy
 fit31(c,q)
 return q
end
-- Cache target coordinates, never cached occupancy. Bounded search also works on smaller maps.
local function southwest31(c,care)
 local side=math.min(32,math.floor(c.n/5))
 local slot=care and "garden" or "other"
 local first=c.sw31[slot] or 0
 for i=first,side*side-1 do
  local x,y=2+i%side,2+math.floor(i/side)
  local k=key(c,x,y)
  if not c.res[k] and not c.taken[k] and not c.proposed[k] and openPlot29(k)
    and free(c,k,x,y,"tree",care) then
   c.sw31[slot]=i+1
   c.proposed[k]=true
   return {k,x,y,sw31=true,next37=i+1,slot37=slot}
  end
 end
 c.sw31[slot]=side*side
end
local function destination(c,j,kind,name)
 local care=garden[name]
 if c.transplant and kind=="tree" then
  local dest=southwest31(c,care)
  if dest then return dest end
 end
 local cursor=care and "garden" or kind
 local list=c.spots
 if not list then
  list={} c.spots=list
  local function point(x,y)
   if x>=2 and y>=2 and x<c.n-2 and y<c.n-2 then list[#list+1]={x,y} end
  end
  for r=1,10 do
   for x=j.x-r,j.u+r do point(x,j.y-r) point(x,j.v+r) end
   for y=j.y-r+1,j.v+r-1 do point(j.x-r,y) point(j.u+r,y) end
  end
 end
 for n=c.next[cursor] or 1,#list do
  local x,y=list[n][1],list[n][2]
  local k=key(c,x,y)
  if free(c,k,x,y,kind,care) and (kind~="animal" or openPlot29(k)) and (not c.transplant or (kind~="tree" and j.group~="wonders") or openPlot29(k) or (not X.AreaMgr and not care and j.group~="wonders")) then c.next[cursor]=n+1 c.proposed[k]=true return {k,x,y} end
 end
end
local function existing(c,name)
 local l=c.map.Things:FindBuildingForName(name)
 if l and num(l.Count)>0 then return assert(l[0]) end
end
local function sample(h,a)
 local n=a.def.Name
 if type(n)~="string" or #n>32 or not n:match("^[%w_]+$") then n="?" end
 return {name=n,where=n.."("..h.x..","..h.y..")"}
end
local high27={TreePoplar=true,TreePine=true,TreePine_Big=true,TreePear=true,TreeGinkgo=true,TreeGinkgo_Big=true}
local low27={Grass=true,LongGrass=true,IceGrass=true,Reed=true,Lotus=true,Healroot=true,Mushroom=true,IceFlower1=true}
local species27={Rabbit=true,Wolf=true,Snake=true,Boar=true,Bear=true,Chicken=true,Turtle=true,Frog=true,Cat=true,Cattle=true,Tiger=true}
local freeArea27=onOpenPlot29
local function animal27(a,hostile)
 local race=X.g_emNpcRaceType.Animal
 local neutral=X.Fight.g_emFightCamp.None
 return race~=nil and neutral~=nil and a.Race and species27[a.Race.Name] and a.Race.RaceType==race
  and a.IsAlive==true and a.IsDisciple==false
  and ((not hostile and a.Camp==neutral and a.IsEnemyThing==false)
    or (hostile and a.IsEnemyThing==true and X.Fight.g_emFightCamp.Enemy~=nil and a.Camp==X.Fight.g_emFightCamp.Enemy))
  and a.IsBoss==false and a.IsEliteEnemy==false and a.IsLingShou==false and a.IsSmartRace==false
  and a.ThinkableAnimal==false and a.IsGrowthLingShou==false and a.IsMiniFollower==false
  and a.IsVistor==false and a.IsWalkTrader==false and a.BrAnimalData==nil and not a.HumanFromAnimal
  and not a.IsPuppet and not a.IsFlying and not a.IsJumping
end
local function plant27(a)
 local n=a.def.Name
 local kind=high27[n] and "HighPlant" or ((low27[n] or wild[n]) and "LowPlant")
 return kind and matches(a,kind) and num(a.Count)==1 and a.bLingPlant==false and a.InYunYang==false
  and not a.areaLingPlant and a.GlowPlant==false
end
local function safe27(c,h)
 local k=h.k
 for _,p in ipairs(c.threats) do
  if math.abs(h.x-p[1])<=8 and math.abs(h.y-p[2])<=8 then return false end
 end
 local t=c.map.Terrain:GetTerrain(k)
 return t and t.IsWater==false and num(t.IsFloor)==0 and not virtual(c,k)
  and not at(c,k,c.T.Building) and not at(c,k,c.T.Item) and freeArea27(k)
end
local function valid27(c,h,a,isAnimal)
 if not (a and a.IsValid and num(a.Key)==h.k and a.IsPlayerThing==false and not a.AtRoom and not locked(a)) then return false end
 if isAnimal then return a.ThingType==c.T.Npc and animal27(a) end
 if a.ThingType~=c.T.Plant then return false end
 if a.def.Name~="RockJade" then return plant27(a) end
 -- This exception never applies to the exterior doorstep or the regular building modes.
 if not c.hallGrid[h.k] or not matches(a,"Mine") or num(a.Count)~=1 or a.bLingPlant~=false
   or a.InYunYang~=false or a.GlowPlant~=false or a.areaLingPlant or a:CheckCommandSingle("Mine") then return false end
 local t=c.map.Terrain:GetTerrain(h.k)
 if not t or not ground[t.Name] or at(c,h.k,c.T.Npc) then return false end
 local l=c.map.Things:GetThingsAtGrid(h.k)
 if not l or num(l.Count)~=1 or num(l[0].ID)~=num(a.ID) then return false end
 for u=h.x-1,h.x+1 do for v=h.y-1,h.y+1 do
  local k=key(c,u,v)
  if not k or at(c,k,c.T.Building) or virtual(c,k) then return false end
 end end
 return true
end
-- Full palace only. Check ordinary water against the last completed survey again at write time.
local ordinary35={ShallowWater=true,DepthWater=true,DepthDepthWater=true}
local function water36(c,j,h,t)
 if not c.transplant then return "未選全宮" end
 if h.pool then return "金蓮池位" end
 if t.IsWater~=true or not ordinary35[t.Name] then return "特殊水" end
 if t.IsFloor==nil or num(t.IsFloor)~=0 then return "地板未排除" end
 local k=h.k
 if not openPlot29(k) then return "管理區或未核實" end
 if virtual(c,k) then return "藍圖" end
 for i,ty in ipairs(c.types) do
  if at(c,k,ty) then return ({"物品","植物","人物動物","建築"})[i] end
 end
 -- Empty cells can have no collection. All four individual layers must also be empty.
 local l=c.map.Things:GetThingsAtGrid(k)
 if l and num(l.Count)~=0 then return "格有物件" end
 if j.group=="wonders" and h.leave then return nil,true end
 if not c.set35 then return "無填水接口" end
 if c.build then
  local allow=c.permit35 and c.permit35[k]
  if j.cx and c.waterPermit37 then allow=c.waterPermit37[j.label][k] end
  if not allow or allow.label~=j.label or allow.name~=t.Name then return "與預覽不符" end
 end
end
local function wetBlock36(j,h,t,why)
 local name=t.Name
 if type(name)~="string" or #name>24 or not name:match("^[%w_]+$") then name="未知水域" end
 j.wet36=j.label.."("..h.x..","..h.y..") "..name.." "..why
end
local function noteWater36(c,j)
 if j.wet36 and #c.notes36<2 then
  for _,s in ipairs(c.notes36) do if s==j.wet36 then return end end
  c.notes36[#c.notes36+1]=j.wet36
 end
end
local function canMove35(c,h,a)
 return c.transplant and not h.pool and a and valid27(c,h,a,true) and safe27(c,h)
end
local function wild35(c,h,a)
 local ok,v=pcall(canMove35,c,h,a)
 return ok and v
end
-- Only hostile wild animals physically on a construction footprint are eligible.
-- Other opponents within eight cells still veto the job.
local function enemy36(c,j,h,a)
 if not c.transplant or h.pool then return false end
 if not c.foot36[h.k] then
  local core=false
  if j.seen[h.k] then
   for _,slot in ipairs(j.cells) do
    if slot.k==h.k and not slot.leave and not slot.pool then core=true break end
   end
  end
  if not core then return false end
 end
 if not (a and a.IsValid and a.ThingType==c.T.Npc and a.IsPlayerThing==false and not a.AtRoom
  and not locked(a) and animal27(a,true) and num(a.Key)==h.k) then return false end
 local id=num(a.ID)
 if c.evict35[id] or (c.build and not (c.allowed36 and c.allowed36[id]==h.k)) then return false end
 local t=c.map.Terrain:GetTerrain(h.k)
 local l=c.map.Things:GetThingsAtGrid(h.k)
 return t and t.IsWater==false and num(t.IsFloor)==0 and openPlot29(h.k) and not virtual(c,h.k)
  and not at(c,h.k,c.T.Item) and not at(c,h.k,c.T.Building) and l and num(l.Count)==1
  and num(l[0].ID)==id and num(at(c,h.k,c.T.Npc).ID)==id
end
local function qualified36(c,j,h,a)
 local ok,v=pcall(enemy36,c,j,h,a)
 return ok and v
end
local function threats36(c,j,p)
 for _,v in ipairs(c.threats) do
  if inside(j,v[1],v[2],8) then
   local h={k=v.k,x=v[1],y=v[2]}
   if not qualified36(c,j,h,v.a) then return false end
   local r={h=h,id=num(v.a.ID),name=v.a.Race.Name,enemy=true}
   p.animal[#p.animal+1]=r
   p.npc36[h.k]=r
  end
 end
 return true
end
local function landing36(c,j,x,y)
 if inside(j,x,y,8) or (x>=c.o-7 and x<=c.o+129 and y>=c.o-7 and y<=c.o+129) then return end
 local k=key(c,x,y)
 if not free(c,k,x,y,"animal") or not openPlot29(k) or not ground[c.map.Terrain:GetTerrain(k).Name] then return end
 local l=c.map.Things.m_lisNpcs
 for i=0,num(l.Count)-1 do
  local a=l[i]
  if a and a.IsValid and c.g:KeyVaild(a.Key) then
   local q=c.g:Key2P(a.Key)
   if math.abs(x-num(q[0]))<=8 and math.abs(y-num(q[1]))<=8 then return end
  end
 end
 for u=x-8,x+8 do for v=y-8,y+8 do
  local b=key(c,u,v)
  if b and (c.res[b] or at(c,b,c.T.Building) or virtual(c,b) or not openPlot29(b)) then return end
 end end
 return {k,x,y}
end
local function away36(c,j,r)
 local prior=c.planned36[r.id]
 if prior and prior.from==r.h.k then return prior.dest end
 for i=4,16,4 do
  for _,x in ipairs({i,c.n-1-i}) do for _,y in ipairs({i,c.n-1-i}) do
   local near=false
   for _,spot in ipairs(c.land36) do
    if math.abs(x-spot[2])<=8 and math.abs(y-spot[3])<=8 then near=true break end
   end
   local d=not near and landing36(c,j,x,y)
   if d then c.land36[#c.land36+1]=d c.proposed[d[1]]=true return d end
  end end
 end
end
-- Strict, single-object, non-owned wild growth and ordinary stones only.
local function debris37(c,j,h,a,t)
 if not c.transplant or a.ThingType~=c.T.Plant or not a.IsValid or a.AtRoom or locked(a)
  or a.IsPlayerThing~=false or a.bLingPlant~=false or a.GlowPlant~=false or a.InYunYang~=false
  or a.areaLingPlant or num(a.Key)~=h.k or num(a.Count)~=1 or not openPlot29(h.k)
  or t.IsWater~=false or num(t.IsFloor)~=0 then return end
 local l=c.map.Things:GetThingsAtGrid(h.k)
 if not l or num(l.Count)~=1 or num(l[0].ID)~=num(a.ID) or virtual(c,h.k)
  or at(c,h.k,c.T.Npc) or at(c,h.k,c.T.Item) or at(c,h.k,c.T.Building) then return end
 local n=a.def.Name
 if c.build then
  local s=c.cutPermit37 and c.cutPermit37[j.label][h.k]
  if not s or s.label~=j.label or s.name~=n or s.id~=num(a.ID) then return end
 end
 if rockKind(a) then
  if rockCheck(c,h,a,t) or (n~="LittleRock" and a:CheckCommandSingle("Mine")) then return end
  return "rock"
 end
 if ground[t.Name] and plant27(a) and n~="TreeGinkgo_Big" then return "grass" end
end
-- Only transient obstructions go back on the queue. A partial room is never rebuilt.
local function temporary40(why)
 return why=="人物動物" or why=="使用中" or why=="草木待複查"
end
local function hold40(j,h,why)
 j.block40=h
 return nil,why
end
local function check(c,j)
 j.obstacle=nil j.wet36=nil j.block40=nil
 local T=c.T
 if c.grassOnly then
  if unsafe(c,j) then return nil,"敵對附近" end
  local p={grass={},rock={},item={},tree={}}
  for _,h in ipairs(j.cells) do
   local k=h.k
   local a=at(c,k,T.Plant)
   if a and classify(a,T,false)=="grass" and num(a.Key)==k and not h.pool then
    local t=c.map.Terrain:GetTerrain(k)
    local l=c.map.Things:GetThingsAtGrid(k)
    if t and t.IsWater==false and num(t.IsFloor)==0 and not virtual(c,k)
     and not at(c,k,T.Item) and not at(c,k,T.Npc) and not at(c,k,T.Building)
     and l and num(l.Count)==1 and num(l[0].ID)==num(a.ID) and c.map:CheckGridWalkAble(k,c.strict) then
     p.grass[#p.grass+1]={a=a,id=num(a.ID),k=k,n=num(a.Count),kind="grass",name=a.def.Name}
    end
   end
  end
  if #p.grass==0 then return nil,"無需清理" end
  return p
 end
 if j.unique and existing(c,j.unique) then return nil,"已有" end
 local same=0
 for _,a in ipairs(j.parts) do
  local prev=at(c,a[1],T.Building)
  if prev and prev.def.Name==a[2] and num(prev.Key)==a[1] and prev.BuildingState==X.g_emBuildingState.Working then same=same+1 end
  if not c.mgr:GetDef(T.Building,a[2],false) or (a[3] and not c.mgr:GetDef(T.Item,a[3],false)) then return nil,"缺定義" end
 end
 if same==#j.parts then return nil,"已有" end
 if same>0 and c.transplant and j.group=="rooms" then
  local onlyVases=true
  for _,part in ipairs(j.parts) do
   local b=at(c,part[1],T.Building)
   if not (b and b.def.Name==part[2] and num(b.Key)==part[1] and b.BuildingState==X.g_emBuildingState.Working)
    and not (part[2]=="Building_SmallVase" and not b and not virtual(c,part[1])) then onlyVases=false break end
  end
  if onlyVases then return nil,"已有" end
 end
 if same>0 then return nil,"部分已建" end
 local plan={grass={},rock={},tree={},item={},water={},animal={},npc36={},shore=0}
 if j.cx and unsafe(c,{x=j.cx-10,y=j.cy-10,u=j.cx+10,v=j.cy+10}) then return nil,"敵對附近" end
 if not threats36(c,j,plan) then return nil,"敵對附近" end
 local allowRock=c.rock and j.group~="wonders"
 local function add(a,h,t)
  if a.ThingType==T.Npc then
   local v=plan.npc36[h.k]
   if v and v.id==num(a.ID) and (v.enemy or wild35(c,h,a)) then return end
   return "人物動物"
  end
  if j.cx then
   if a.ThingType==T.Item then return "保護物品" end
   local kind=debris37(c,j,h,a,t)
   if not kind then return "保護或未預覽物件" end
   plan[kind][#plan[kind]+1]={h=h,k=h.k,a=a,id=num(a.ID),name=a.def.Name,kind=kind}
   return
  end
  if c.transplant and a.ThingType==T.Plant and (high27[a.def.Name] or low27[a.def.Name] or wild[a.def.Name] or a.def.Name=="TreeGinkgo_Dead") then
   local token=c.yard38.by[h.k]
   if not c.strict and token and token.id==num(a.ID) and token.name==a.def.Name then return end
   return "草木待複查"
  end
  if c.transplant and not c.strict and a.ThingType==T.Item and a.def.Name=="Item_Shit" then
   local permit=c.yard38.by[h.k]
   if permit and permit.waste and permit.id==num(a.ID) and permit.n==num(a.Count) then return end
  end
  if h.spare31 and (leave31(c,a,h.k) or loose38(c,a,h.k)) then
   plan.kept31=(plan.kept31 or 0)+1
   return
  end
  if c.transplant and a.ThingType==T.Item and a.def.Name=="Item_Shit" then return "糞便佔用必建格" end
  if box31(a.def.Name) then return "原位保留箱骸" end
  local kind,why=classify(a,T,allowRock,c.transplant)
  if kind=="tree" and not trees[a.def.Name] and
   (t.IsWater or num(t.IsFloor)~=0 or not ground[t.Name] or h.pool) then return "保護地表" end
  if not kind then return why end
  if kind=="rock" then
   local why=rockCheck(c,h,a,t)
   if why then return why end
  end
  if h.leave and kind=="grass" then return end
  if num(a.Key)~=h.k then return "跨格物件" end
  plan[kind][#plan[kind]+1]={a=a,id=num(a.ID),k=h.k,n=num(a.Count),kind=kind,name=a.def.Name}
 end
 for _,h in ipairs(j.cells) do
  local k=h.k
  local t=c.map.Terrain:GetTerrain(k)
  if not t or type(t.IsWater)~="boolean" then return nil,"地形未知" end
  if t.IsWater and not (h.pool and (t.Name=="ShallowWater" or t.Name=="LingWater")) then
   local reason,keep=water36(c,j,h,t)
   if reason then wetBlock36(j,h,t,reason) return nil,"水域" end
   if keep then plan.shore=plan.shore+1
   else plan.water[#plan.water+1]={h=h,name=t.Name} end
  end
  if (h.pool or j.unique and j.group=="wonders") and num(t.IsFloor)~=0 then return nil,"地板" end
  if virtual(c,k) or at(c,k,T.Building) then return nil,"建築藍圖" end
  local npc=at(c,k,T.Npc)
  if plan.npc36[k] then
   if h.pool or not npc or num(npc.ID)~=plan.npc36[k].id then return nil,"人物動物" end
  elseif npc then
   if j.cx or not wild35(c,h,npc) then return hold40(j,h,"人物動物") end
   plan.animal[#plan.animal+1]={h=h,id=num(npc.ID),name=npc.Race.Name}
   plan.npc36[k]=plan.animal[#plan.animal]
  end
  if j.cx then
   if at(c,k,T.Item) then return nil,"保護物品" end
   if not openPlot29(k) then return nil,"保護區" end
  end
  local found={}
  local before=#plan.rock
  local l=c.map.Things:GetThingsAtGrid(k)
  if l then for i=0,num(l.Count)-1 do
   local a=assert(l[i])
   if found[num(a.ID)] then return nil,"格資料重複" end
   local why=add(a,h,t)
   if why then
    if a.ThingType==T.Plant then
     j.obstacle=sample(h,a)
     j.obstacle.token=h.x*c.n+h.y
     if why=="保護植物" then
      local tag=a.InYunYang and "蘊養" or a.areaLingPlant and "靈植區" or a.bLingPlant and "靈植" or a.GlowPlant and "發光" or "歸屬"
      j.obstacle.surface="保護植物("..tag..")"
     end
     if why=="保護地表" then
      local name=t.Name
      if type(name)=="string" and #name<=20 and name:match("^[%w_]+$") then
       j.obstacle.surface=h.pool and "池位" or (num(t.IsFloor)~=0 and "地板" or name)
      end
     end
    end
    return hold40(j,h,why)
   end
   found[num(a.ID)]=true
  end end
  for _,ty in ipairs(c.movable) do
   local a=at(c,k,ty)
   if a and not found[num(a.ID)] then return nil,"格資料不符" end
  end
  if j.cx and at(c,k,T.Plant) then
   if not l or num(l.Count)~=1 then return nil,"混用格" end
  elseif #plan.rock>before then
   if num(l.Count)~=1 or not at(c,k,T.Plant) then return nil,"岩格混用" end
  elseif not t.IsWater and not c.map:CheckGridWalkAble(k,c.strict) then return nil,"山地或不通" end
 end
 if c.clear then
  -- Dry clearance leaves trees and items in place. These are never moved by this path.
  plan.tree={} plan.item={}
  if #plan.rock+#plan.grass==0 then return nil,"無需清理" end
  return plan
 end
 c.proposed={} c.spots=nil c.next={} c.land36={}
 if c.strict then
  local cursor=c.cursor37 or {}
  c.sw31={garden=cursor.garden,other=cursor.other}
 end
 if c.transplant and not c.strict then
  for _,v in pairs(c.planned36) do c.land36[#c.land36+1]=v.dest end
 end
 for _,kind in ipairs({"animal","tree","item"}) do for _,r in ipairs(plan[kind]) do
  if r.enemy then
   r.dest=away36(c,j,r)
   if not r.dest then return nil,"敵獸無安全落點" end
  else r.dest=destination(c,j,kind,r.name) end
  if not r.dest then
   if kind=="animal" then return nil,"人物動物" end
   if kind=="tree" then
    local xy=c.g:Key2P(r.k)
    j.obstacle=sample({x=num(xy[0]),y=num(xy[1])},r.a)
   end
   return nil,"無安全落點"
  end
 end end
 return plan
end
-- Search nearest first. Keep overlap so a partially built room cannot spawn twice.
local offsets32={}
for n=1,5 do
 for _,d in ipairs({{-n,0},{n,0},{0,n},{0,-n}}) do offsets32[#offsets32+1]=d end
end
-- Fallback for the 7x7 bedroom. Never expand clearance to the alternate plot.
local function cause41(c,j,why)
 local h=j.block40
 if not h then return why end
 local k=h.k
 local a=at(c,k,c.T.Plant)
 local item=at(c,k,c.T.Item)
 local kind=why
 if item and item.def.Name=="Item_TWJ_Coffer" then kind="寶庫同格"
 elseif at(c,k,c.T.Npc) then kind="人物動物"
 elseif item then kind="同格物資"
 elseif a then
  local t=c.map.Terrain:GetTerrain(k)
  local l=c.map.Things:GetThingsAtGrid(k)
  if a.InYunYang then kind="蘊養"
  elseif a.bLingPlant or a.areaLingPlant then kind="靈植"
  elseif a.AtRoom or not openPlot29(k) then kind="管理區"
  elseif locked(a) then kind="鎖定"
  elseif not l or num(l.Count)~=1 then kind="混用"
  elseif t and (t.IsWater or num(t.IsFloor)~=0) then kind="水或地板"
  elseif a.GlowPlant then kind="發光"
  elseif a.IsPlayerThing then kind="有歸屬"
  elseif a.InYunYang~=false or a.bLingPlant~=false then kind="標記未明"
  else kind="未核准" end
 end
 return (a and sample(h,a).name.." " or "")..kind
end
local function alternate41(c,j,survey)
 if j.label~="院44" or j.delta31 or not j.full31 or unsafe(c,j) then return end
 for _,h in ipairs(j.cells) do
  if virtual(c,h.k) or at(c,h.k,c.T.Building) then return end
 end
 for i,v in ipairs(offsets32) do
  if i>12 then break end
  if survey or c.alt41[i] then
   local q=shift31(c,j,v[1],v[2])
   if q and not unsafe(c,q) and #q.parts==#j.full31 then
    local clear=true
    for _,h in ipairs(q.cells) do
     local k=h.k
     local t=c.map.Terrain:GetTerrain(k)
     local list=c.map.Things:GetThingsAtGrid(k)
     if not t or not ground[t.Name] or t.IsWater~=false or num(t.IsFloor)~=0 or
       not openPlot29(k) or virtual(c,k) or (list and num(list.Count)>0) or
       not c.map:CheckGridWalkAble(k,c.strict) or at(c,k,c.T.Building) or
       at(c,k,c.T.Npc) or at(c,k,c.T.Plant) or at(c,k,c.T.Item) then clear=false break end
    end
    if clear then
     if survey then
      c.alt41[i]=true
      c.first41=c.first41 or q.delta31
     else
      local p=check(c,q)
      if p and #p.rock+#p.water+#p.animal+#p.item+#p.tree+#p.grass==0 then
       q.retry40=true
       reserve(c,q)
       return q,p
      end
     end
    end
   end
  end
 end
end
local function avoid41(why)
 return why=="草木待複查" or why=="保護植物" or why=="原位保留箱骸" or
  why=="寶庫" or why=="保護物品" or why=="糞便佔用必建格"
end
local function report44(c,j,why)
 local h=j.block40
 c.block41=(h and ("("..h.x..","..h.y..")") or "")..cause41(c,j,why)
end
local function inspectRoom31(c,j)
 j.full31=j.parts
 fit31(c,j)
 local p,why=check(c,j)
 if p then return j,p end
 -- A completed translated room can overlap only part of the original template.
 if why=="部分已建" or why=="建築藍圖" or (j.label=="院44" and why~="已有") then
  for _,v in ipairs(offsets32) do
   local matched=true
   for _,a in ipairs(j.full31) do
    local pos=c.g:Key2P(a[1])
    local k=key(c,num(pos[0])+v[1],num(pos[1])+v[2])
    local b=k and at(c,k,c.T.Building)
    if not (b and b.def.Name==a[2] and num(b.Key)==k and b.BuildingState==X.g_emBuildingState.Working) and
       not (k and not b and a[2]=="Building_SmallVase" and not virtual(c,k)) then
     matched=false break
    end
   end
   if matched then
    j.dx38=v[1] j.dy38=v[2]
    for _,h in ipairs(j.cells) do
     local k=key(c,h.x+v[1],h.y+v[2])
     if k then c.res[k]=true end
    end
    return j,nil,"已有"
   end
  end
 end
 if c.transplant and j.label=="院44" and (not c.build or c.patch40) and avoid41(why) then
  report44(c,j,why)
  -- Give the original position first chance after the normal programme of checks.
  return j,nil,why
 end
 local ob=j.obstacle
 local n=ob and ob.name
 if c.patch40 and why=="草木待複查" then return j,nil,why end
 if not n or not (box31(n) or n=="Grass" or n=="LongGrass" or (why=="保護植物" and n=="TreePine_Big")) then return j,nil,why end
 for _,h in ipairs(j.cells) do
  if at(c,h.k,c.T.Building) or virtual(c,h.k) then return j,nil,why end
 end
 for index,v in ipairs(offsets32) do
  if index%4==1 and index>1 then coroutine.yield() end
  c.proposed={}
  local q=shift31(c,j,v[1],v[2])
  if q then
   local plan=check(c,q)
   if plan then reserve(c,q) return q,plan end
  end
 end
 return j,nil,why
end
local function inc(c,why)
 c.reasons[why]=(c.reasons[why] or 0)+1
end
local function gap40(c,j,why)
 if not c.transplant or j.cx then return end
 local h=j.block40 or j.cells[1]
 c.gaps40[j.label]=j.label.."("..h.x..","..h.y..")"..why
end
local function prior40(c,j)
 local g=c.prior40
 g[j.group]=g[j.group]+1
end
local function target41(h)
 if h.hall then return "StoneRoof","Item_JadeLeftover" end
 return "WoodRoof","Item_WoodLeftover"
end
local function snapshot41(c,j)
 for _,a in ipairs(j.parts) do
  if a[2]=="Wall" or a[2]=="Door" then
   local p=c.g:Key2P(a[1])
   local k=key(c,num(p[0])+(j.dx38 or 0),num(p[1])+(j.dy38 or 0))
   local b=k and at(c,k,c.T.Building)
   if b and b.IsValid and b.ID and b.def.Name==a[2] and num(b.Key)==k and
    b.BuildingState==X.g_emBuildingState.Working and not virtual(c,k) then
    local def,stuff=target41(j)
    local d,s=b.RoofDef,b.RoofStuff
    c.snap41[k]={id=b.ID,d=d,s=s,label=j.label,name=a[2]}
    if ((d and d~="") or (s and s~="")) and (d~=def or s~=stuff) then
     c.different41=c.different41+1
     if a[2]=="Door" then c.door41=(c.door41 or 0)+1 end
    end
   end
  end
 end
end
local enqueue38,record39
local function saveplan(c,j,p,why)
 if why=="水域" and c.transplant then noteWater36(c,j) end
 local ob=j.obstacle
 if ob and not p and why~="使用中" then
  local prev=c.examples[ob.name]
  c.examples[ob.name]={hits=(prev and prev.hits or 0)+1,where=prev and prev.where or ob.where,reason=prev and prev.reason or ob.surface or why}
 end
 if j.hall and (c.rock or c.grassOnly) then
  c.hall=p and ("草"..#p.grass.." 岩"..#p.rock..(c.transplant and " 移植"..#p.tree or "")) or (why..(ob and " "..ob.where or "")..(ob and ob.name=="RockJade" and " 見正殿查礦" or ""))
 end
 if p then
  if c.rock then
   j.understood={}
   for _,r in ipairs(p.rock) do j.understood[r.k]={r.id,r.name} end
  end
  for _,r in ipairs(p.tree) do
   if garden[r.name] then c.plants[r.name]=c.plants[r.name]+1 end
  end
  if j.delta31 then c.shift31=c.shift31+1 end
  c.omit31=c.omit31+(j.omit31 or 0)
  c.kept31=c.kept31+(p.kept31 or 0)
  for _,m in ipairs(p.tree) do if m.dest.sw31 then c.planted31=c.planted31+1 end end
  if c.transplant then
   for _,v in ipairs(p.water) do
    if not c.water35[v.h.k] then
     c.water35[v.h.k]={label=j.label,name=v.name}
     c.wet35=c.wet35+1
     c.first35=c.first35 or (" ("..v.h.x..","..v.h.y..")")
    end
   end
   for _,v in ipairs(p.animal) do
    if not v.enemy or not c.planned36[v.id] then c.wild35=c.wild35+1 end
    if v.enemy then
     if not c.planned36[v.id] then c.hostiles36=c.hostiles36+1 end
     c.planned36[v.id]={from=v.h.k,dest=v.dest}
     c.approve36[v.id]=v.h.k
    end
    c.taken[v.dest[1]]=true
   end
  end
  c.ready=c.ready+1
  c.by[j.group]=c.by[j.group]+1
  for _,kind in ipairs({"tree","item","grass","rock"}) do
   c.est[kind]=c.est[kind]+#p[kind]
   for _,a in ipairs(p[kind]) do if a.dest then c.taken[a.dest[1]]=true end end
  end
  c.work[#c.work+1]=j
 elseif why=="無需清理" then c.empty=c.empty+1
 elseif why=="已有" then
  j.old40=true prior40(c,j)
  if j.label=="院44" and c.transplant then
   c.room41=j.dx38 and ("已建 偏移("..j.dx38..","..j.dy38..")") or "已建 原位"
  end
  if not c.build and c.transplant and j.group=="rooms" then
   if not pcall(snapshot41,c,j) then c.snapError41=true end
  end
  c.had=c.had+1 enqueue38(c,j)
  if c.build and not c.clear then
   for _,a in ipairs(j.parts) do
    local k=a[1]
    if j.dx38 then
     local pos=c.g:Key2P(k)
     k=key(c,num(pos[0])+j.dx38,num(pos[1])+j.dy38)
    end
    local b=j.unique and existing(c,j.unique) or (k and at(c,k,c.T.Building))
    if b and b.def.Name==a[2] then record39(c,b,j.label.." "..a[2]) end
   end
  end
 elseif why=="人物動物" or why=="使用中" or (c.transplant and why=="草木待複查")
  or (c.patch40 and j.label=="院44" and avoid41(why)) then
  c.wait=c.wait+1 c.work[#c.work+1]=j
 else gap40(c,j,why) inc(c,why) end
end
local function mark(c,x,y)
 for a=x-10,x+10 do for b=y-10,y+10 do
  local k=key(c,a,b)
  if k then c.res[k]=true end
 end end
end
-- Down-facing footprints, anchored at collider value 3. Only these cells ever enter check().
local function wonder37(c,w,x,y)
 local j=job(w[2],"wonders")
 j.unique=w[1] j.cx=x j.cy=y
 j.parts={{key(c,x,y),w[1],nil,X.g_emThingDir.Down}}
 for u=x-1,x+(w[1]=="Building_OuterWorld" and 1 or 2) do
  for v=y-1,y+(w[1]=="Building_DiMu" and 0 or 1) do cell(c,j,u,v) end
 end
 return j
end
local function surroundings37(c,k)
 if virtual(c,k) or at(c,k,c.T.Building) or at(c,k,c.T.Item) then return "建築或物品" end
 if not openPlot29(k) then return "保護區" end
 local t=c.map.Terrain:GetTerrain(k)
 if not t or t.IsFloor==nil or num(t.IsFloor)~=0 then return "保護地表" end
 if t.IsWater~=false and not (t.IsWater==true and ordinary35[t.Name]) then return "特殊水" end
 local a=at(c,k,c.T.Plant)
 if a and (a.IsPlayerThing or a.bLingPlant or a.InYunYang or a.areaLingPlant or a.GlowPlant or box31(a.def.Name)) then return "保護物件" end
 local npc=at(c,k,c.T.Npc)
 if npc and not animal27(npc) then return "人物動物" end
 return t.IsWater and 1 or 0
end
-- Cache only while searching. Execution always reads the complete envelope again.
local function envelope37(c,j,cache)
 local shore=0
 for x=j.cx-10,j.cx+10 do for y=j.cy-10,j.cy+10 do
  local token=x*c.n+y
  local slot=cache and cache[token]
  if not slot then
   local k=key(c,x,y)
   if not k then return "邊界" end
   slot={k}
   if cache then
    cache[token]=slot
    cache.budget=cache.budget+1
    if cache.budget>=180 then cache.budget=0 coroutine.yield() end
   end
  end
  local k=slot[1]
  if (c.res[k] and c.owner37[k]~=j.unique) or c.taken[k] then return "預留區" end
  if not j.seen[k] then
   if not slot[2] then slot[2]=surroundings37(c,k) end
   if type(slot[2])=="string" then
    if slot[2]=="特殊水" then wetBlock36(j,{x=x,y=y},c.map.Terrain:GetTerrain(k),slot[2]) return "水域" end
    return slot[2]
   end
   shore=shore+slot[2]
  end
 end end
 j.shore37=shore
end
local function claim37(c,j)
 for u=j.cx-10,j.cx+10 do for v=j.cy-10,j.cy+10 do
  local k=key(c,u,v)
  c.res[k]=true c.owner37[k]=j.unique
 end end
end
local function grade37(p)
 local n=#p.water
 if n>0 then return n<=3 and 3 or 4 end
 if #p.rock+#p.tree+#p.item+#p.animal>0 then return 2 end
 for _,v in ipairs(p.grass) do if v.name~="Grass" and v.name~="LongGrass" then return 2 end end
 return #p.grass>0 and 1 or 0
end
local function pick37(c,j)
 local why=envelope37(c,j)
 if why then return nil,why end
 return check(c,j)
end
local function seek(c,w)
 local name,title,x,y=w[1],w[2],w[3],w[4]
 local prev=existing(c,name)
 if prev then
  if c.build and not c.clear then record39(c,prev,title.." "..name) end
  local registered=c.map.Things:FindBuildingForName(name)
  local placed=prev.IsValid and at(c,num(prev.Key),c.T.Building)
  if registered and num(registered.Count)==1 and placed and placed.IsValid and placed.def.Name==name and
    placed.ID and placed.ID==prev.ID and placed.Key==prev.Key and prev.BuildingState==X.g_emBuildingState.Working then
   c.had=c.had+1 c.prior40.wonders=c.prior40.wonders+1
   local pos=c.g:Key2P(num(prev.Key))
   c.results37[name]="有("..num(pos[0])..","..num(pos[1])..")"
  else c.results37[name]="未核實" inc(c,"奇觀未完工") end
  return
 end
 if c.patch40 then c.results37[name]="未找到" return end
 if not c.mgr:GetDef(c.T.Building,name,false) then inc(c,"缺定義") c.results37[name]="缺定義" return end
 local pool={}
 local function add(a,b)
  if a<11 or b<11 or a>c.n-12 or b>c.n-12 then return end
  local west=a*2<c.n
  local north=b*2>=c.n
  local zone=(west==(name~="Building_OuterWorld") and north==(name=="LingShu")) and 0 or 1
  local tx,ty=x,y
  if name=="LingShu" then tx,ty=12,c.n-13 end
  pool[#pool+1]={a,b,zone,(a-tx)^2+(b-ty)^2}
 end
 local approved=c.sitesPermit37 and c.sitesPermit37[name]
 if approved then
  for _,s in ipairs(approved) do add(s.x,s.y) end
 else
  for a=11,c.n-12 do
   if a%24==0 then coroutine.yield() end
   for b=11,c.n-12 do
    if (a==x and b==y) or a+10<c.o+1 or a-10>c.o+121 or b+10<c.o+1 or b-10>c.o+121 then add(a,b) end
   end
  end
  table.sort(pool,function(a,b)
   if a[3]~=b[3] then return a[3]<b[3] end
   if a[4]~=b[4] then return a[4]<b[4] end
   if a[1]~=b[1] then return a[1]<b[1] end
   return a[2]<b[2]
  end)
 end
 local best,first,reason={},nil,nil
 local cache={budget=0}
 for i,pos in ipairs(pool) do
  if i%32==0 then c.now="選址 "..title.." "..i.."/"..#pool coroutine.yield() end
  local a,b=pos[1],pos[2]
  local near=false
  for _,v in ipairs(best) do
   if v.ideal and math.abs(a-v.j.cx)<=10 and math.abs(b-v.j.cy)<=10 then near=true break end
  end
  if not near then
  local j=wonder37(c,w,a,b)
  local why=envelope37(c,j,cache)
  local p
  if not why then p,why=check(c,j) end
  if p then
   local gr=grade37(p)
   local score=gr*1000000000+#p.water*10000000+pos[3]*1000000+
    (#p.rock+#p.grass+#p.animal)*20000+math.min(1,j.shore37)*10000+pos[4]
   local entry={j=j,p=p,score=score,rank=i,ideal=gr==0 and pos[3]==0 and j.shore37==0}
   -- Keep independent footprints. Adjacent anchors often share the same obstruction.
   local keep=true
   for _,v in ipairs(best) do
    if math.abs(a-v.j.cx)<=10 and math.abs(b-v.j.cy)<=10 and v.score<=score then keep=false break end
   end
   if keep then
    for idx=#best,1,-1 do
     if math.abs(a-best[idx].j.cx)<=10 and math.abs(b-best[idx].j.cy)<=10 then table.remove(best,idx) end
    end
    best[#best+1]=entry
   end
   table.sort(best,function(l,r) if l.score==r.score then return l.rank<r.rank end return l.score<r.score end)
   if #best>5 then table.remove(best) end
   if #best==5 and best[5].ideal and not approved then break end
  elseif not first then first=j reason=why end
  end
 end
 local candidates={}
 c.sites37[name]=candidates
 if #best==0 then
  c.results37[name]="無位"
  if reason=="水域" and first then noteWater36(c,first) end
  inc(c,reason or "無合適選址")
  return
 end
 local head=best[1]
 local j=head.j
 for i,v in ipairs(best) do
  local site={x=v.j.cx,y=v.j.cy}
  candidates[i]=site
  if not c.build then
   for _,h in ipairs(v.p.water) do
    c.altWater37[title][h.h.k]={label=title,name=h.name}
   end
   for _,kind in ipairs({"grass","rock"}) do
    for _,r in ipairs(v.p[kind]) do c.altCut37[title][r.k]={label=title,id=r.id,name=r.name} end
   end
  end
 end
 j.choices37=candidates j.try37=1
 claim37(c,j)
 saveplan(c,j,head.p)
 c.coords[#c.coords+1]=title.."("..j.cx..","..j.cy..")"
 c.results37[name]="候選"..#candidates
 if j.cx~=x or j.cy~=y then c.shift=c.shift+1 end
end
-- Exclude any fallback claimed by a later primary before reporting preview totals.
local function prune37(c)
 for _,j in ipairs(c.work) do
  if j.cx then
   local choices=j.choices37
   for i=#choices,2,-1 do
    local s=choices[i]
    local busy=false
    for x=s.x-10,s.x+10 do
     for y=s.y-10,s.y+10 do
      local k=key(c,x,y)
      if c.res[k] and c.owner37[k]~=j.unique then busy=true break end
     end
     if busy then break end
    end
    if busy then
     local alt=wonder37(c,{j.unique,j.label},s.x,s.y)
     for _,h in ipairs(alt.cells) do
      c.altWater37[j.label][h.k]=nil c.altCut37[j.label][h.k]=nil
     end
     table.remove(choices,i)
    end
   end
   c.results37[j.unique]="候選"..#choices
  end
 end
end
-- A survey authorises individual objects, never the contents of an entire cell.
local function brush38(c,h)
 local k=h.k
 local a=at(c,k,c.T.Plant)
 if c.patch40 and a and (a.IsPlayerThing or a.GlowPlant) then return end
 if not a or not a.IsValid or a.ThingType~=c.T.Plant or locked(a) or a.AtRoom or num(a.Key)~=k
  or a.InYunYang~=false or a.areaLingPlant or a.bLingPlant~=false or num(a.Count)~=1
  or type(a.IsPlayerThing)~="boolean" or type(a.GlowPlant)~="boolean" then return end
 local n=a.def.Name
 if not (matches(a,"HighPlant") and (high27[n] or n=="TreeGinkgo_Dead")
  or matches(a,"LowPlant") and (low27[n] or wild[n])) then return end
 if not safe27(c,h) or at(c,k,c.T.Npc) then return end
 local l=c.map.Things:GetThingsAtGrid(k)
 if not l or num(l.Count)~=1 or num(l[0].ID)~=num(a.ID) then return end
 local t=c.map.Terrain:GetTerrain(k)
 if not (ground[t.Name] or t.Name=="LingSoil" or t.Name=="Mud" or t.Name=="WetLand") then return end
 return a
end
local function waste39(c,h)
 local k=h.k
 if not c.foot36[k] then return end
 local a=at(c,k,c.T.Item)
 if not a or not a.def or a.def.Name~="Item_Shit" or not loose38(c,a,k) or not openPlot29(k)
  or virtual(c,k) or at(c,k,c.T.Npc) or at(c,k,c.T.Plant) or at(c,k,c.T.Building) then return end
 local l=c.map.Things:GetThingsAtGrid(k)
 if not l or num(l.Count)~=1 or l[0].ID~=a.ID then return end
 local t=c.map.Terrain:GetTerrain(k)
 if not t or t.IsWater~=false then return end
 for _,p in ipairs(c.threats) do
  if math.abs(h.x-p[1])<=8 and math.abs(h.y-p[2])<=8 then return end
 end
 return a
end

local function sweepPlan38(c)
 local s=c.yard38
 for _,j in ipairs(c.fixed) do
  for _,h in ipairs(j.cells) do if h.pool then s.pool[h.k]=true end end
 end
 for x=c.o+1,c.o+121 do
  if (x-c.o)%2==1 then c.now="查宮內草木 "..(x-c.o).."/121" coroutine.yield() end
  for y=c.o+1,c.o+121 do
   local k=key(c,x,y)
   local h={k=k,x=x,y=y}
   if not s.pool[k] then
    local a=brush38(c,h) or waste39(c,h)
    if a then
     h.waste=a.def.Name=="Item_Shit"
     h.n=num(a.Count)
     h.id=num(a.ID) h.name=a.def.Name
     local old=c.permit38 and c.permit38[k]
     if not c.build or (old and old.id==h.id and old.name==h.name and old.n==h.n) then
      if h.waste then s.waste=s.waste+1 end
      s.list[#s.list+1]=h s.by[k]=h
     end
    end
   end
  end
 end
end
local function sweepStep38(c)
 local s=c.yard38
 if s.wait then
  local left={}
  for _,h in ipairs(s.wait) do
   local a=at(c,h.k,h.waste and c.T.Item or c.T.Plant)
   local l=c.map.Things:GetThingsAtGrid(h.k)
   local still=a and num(a.ID)==h.id
   if l then for i=0,num(l.Count)-1 do if num(l[i].ID)==h.id then still=true end end end
   if still then
    c.trace37=(h.waste and "清糞便 " or "清草木 ")..h.name.."("..h.x..","..h.y..")"
    assert(s.ticks<36,"清除後原格未核實")
    left[#left+1]=h
   elseif h.waste then s.cleaned=s.cleaned+1 else s.removed=s.removed+1 end
  end
  if #left>0 then s.wait=left s.ticks=s.ticks+1 return true end
  s.wait=nil c.trace37=nil
 end
 if s.idx>#s.list then return false end
 danger(c)
 s.wait={} s.ticks=0
 for i=s.idx,math.min(s.idx+15,#s.list) do
  local h=s.list[i] s.idx=i+1
  local a
  if h.waste then a=waste39(c,h) else a=brush38(c,h) end
  if a and num(a.ID)==h.id and a.def.Name==h.name and num(a.Count)==h.n then
   c.trace37=(h.waste and "清糞便 " or "清草木 ")..h.name.."("..h.x..","..h.y..")"
   s.wait[#s.wait+1]=h
   c.mgr:RemoveThing(a,false,false)
  else s.skipped=s.skipped+1 end
 end
 c.now="清宮內草木及糞便 "..(s.removed+s.cleaned).."/"..#s.list
 return true
end

-- Recheck exact survey identities after a temporary obstruction clears.
-- Repair also permits one unowned ordinary grass plant per blueprint cell.
local function brush40(c,j)
 local h=j.block40
 if not h or h.pool or j.group~="rooms" or c.cut40[h.k] or j.delta31 then return false end
 local a=brush38(c,h)
 if not a then return false end
 local token=c.permit38 and c.permit38[h.k]
 local exact=token and not token.waste and token.id==num(a.ID) and token.name==a.def.Name and token.n==num(a.Count)
 if not exact and not (c.patch40 and c.foot36[h.k] and not c.yard38.pool[h.k] and
  (a.def.Name=="Grass" or a.def.Name=="LongGrass") and a.IsPlayerThing==false and a.GlowPlant==false) then return false end
 c.cut40[h.k]=true
 local ticket={k=h.k,x=h.x,y=h.y,id=num(a.ID),name=a.def.Name}
 c.yard38.wait={ticket} c.yard38.ticks=0
 c.trace37="補清 "..j.label.."("..h.x..","..h.y..")"
 c.mgr:RemoveThing(a,false,false)
 return true
end
local function scan(c)
 layouts(c)
 c.foot36={}
 if c.transplant then
  for _,j in ipairs(c.fixed) do
   for _,h in ipairs(j.cells) do if not h.pool then c.foot36[h.k]=true end end
  end
 end
 danger(c)
 local sites={{"LingShu","樹",15+c.o,106+c.o},{"Building_DiMu","碑",12,12},{"Building_OuterWorld","裂",c.n-13,12}}
 for _,w in ipairs(sites) do
  local b=existing(c,w[1])
  if b then
   local p=c.g:Key2P(num(b.Key))
   mark(c,num(p[0]),num(p[1]))
  end
 end
 if c.scope=="all" or c.scope=="wonders" then
  for _,w in ipairs(sites) do c.now="選址 "..w[2] seek(c,w) coroutine.yield() end
  prune37(c)
 end
 if c.transplant then danger(c) sweepPlan38(c) danger(c) end
 local pending={}
 local function inspect(j,again)
  local q,p,why
  if c.transplant and j.group=="rooms" then
   j.parts=j.full31 or j.parts
   q,p,why=inspectRoom31(c,j)
  else q=j p,why=check(c,j) end
  if c.transplant and again and (why=="人物動物" or why=="使用中") then
   again[#again+1]=j
  else saveplan(c,q,p,why) end
 end
 for i,j in ipairs(c.fixed) do
  c.now="預檢 "..i.."/"..#c.fixed
  if i%3==0 then coroutine.yield() end
  if c.transplant and not c.build and j.label=="院44" then
   j.full31=j.parts
   alternate41(c,j,true)
  end
  if c.patch40 and j.group=="outer" then
   local _,why=check(c,j)
   if why=="已有" then saveplan(c,j,nil,why) else gap40(c,j,"未確認") end
  else inspect(j,pending) end
 end
 local passes=c.transplant and 5 or 2
 for pass=1,passes do
  if #pending==0 then break end
  c.now="預檢複查佔位 "..pass.."/"..passes
  for tick=1,12 do coroutine.yield() end
  danger(c)
  local nextList={}
  for i,j in ipairs(pending) do
   if i%3==0 then coroutine.yield() end
   inspect(j,pass<passes and nextList or nil)
  end
  pending=nextList
 end
 if c.patch40 then
  -- Limit the old palace-wide sweep to the actual missing room footprints.
  local allowed,subset={},{}
  for _,j in ipairs(c.work) do
   if j.group=="rooms" then for _,h in ipairs(j.cells) do if not h.pool then allowed[h.k]=true end end end
  end
  for _,h in ipairs(c.yard38.list) do if allowed[h.k] then subset[#subset+1]=h end end
  c.yard38.list=subset
 end
 c.taken={} c.sw31={} c.planned36={}
end
local function point37(c,k)
 local q=c.g:Key2P(k)
 return "("..num(q[0])..","..num(q[1])..")"
end
local function move(c,r)
 local a=r.a
 local action=({tree="移植",item="搬物",rock="清岩",grass="清草"})[r.kind]
 c.trace37=(c.job37 or "").." "..action.." "..r.name..point37(c,r.k)..(r.dest and "→"..point37(c,r.dest[1]) or "")
 assert(not box31(a.def.Name))
 if r.dest and r.dest.sw31 then assert(openPlot29(r.dest[1])) end
 assert(num(a.ID)==r.id and num(a.Count)==r.n and num(a.Key)==r.k and a.def.Name==r.name)
 assert(classify(a,c.T,c.rock,c.transplant)==r.kind)
 if r.dest then
  local k,x,y=r.dest[1],r.dest[2],r.dest[3]
  c.proposed[k]=nil
  assert(free(c,k,x,y,r.kind,garden[r.name]))
  if garden[r.name] then
   local t=assert(c.map.Terrain:GetTerrain(r.k))
   assert(t.IsWater==false and num(t.IsFloor)==0 and ground[t.Name] and not virtual(c,r.k)
    and not at(c,r.k,c.T.Npc) and not at(c,r.k,c.T.Building))
  end
  c.pending37={r=r,ty=a.ThingType,ticks=0}
  a:SetPostion(k,false,true,false,true)
  return
 else
  assert(r.kind=="grass" or (r.kind=="rock" and c.rock and plainRock[r.name]))
  assert(not at(c,r.k,c.T.Npc) and not at(c,r.k,c.T.Building) and not virtual(c,r.k))
  local present=assert(at(c,r.k,c.T.Plant))
  assert(num(present.ID)==r.id)
  if r.kind=="rock" then
   local xy=c.g:Key2P(r.k)
   local oldTerrain=c.map.Terrain:GetTerrain(r.k)
   assert(not rockCheck(c,{x=num(xy[0]),y=num(xy[1])},a,oldTerrain))
   if oldTerrain.Name=="LingSoil" then r.keep35=true end
  end
  c.mgr:RemoveThing(a,false,false)
 end
 local old=c.map.Things:GetThingsAtGrid(r.k)
 if old then for i=0,num(old.Count)-1 do assert(num(old[i].ID)~=r.id) end end
 c.used[r.kind]=c.used[r.kind]+1 c.trace37=nil
end
-- Rock removal gets a separate tick. Re-read occupants and navigation before building.
local function quarry(c,j,p)
 assert(c.rock and j.group~="wonders")
 if not j.understood then j.understood={} end
 for _,r in ipairs(p.rock) do
  local pair=j.understood[r.k]
  if not pair or pair[1]~=r.id or pair[2]~=r.name then return false end
 end
 j.dug=j.dug or {}
 for i=1,math.min(12,#p.rock) do
  local r=p.rock[i]
  move(c,r)
  if r.keep35 then
   assert(c.map.Terrain:GetTerrain(r.k).Name=="LingSoil","LingSoil changed")
   c.preserved35=c.preserved35+1
  end
  j.understood[r.k]=nil
  j.dug[#j.dug+1]=r.k
 end
 return true
end
-- One confirmed action per animal. Do not act on a different occupant or an occupied landing.
local function relocate35(c,j,r)
 local h=r.h
 local a=at(c,h.k,c.T.Npc)
 local d=r.dest
 if not a or num(a.ID)~=r.id or a.Race.Name~=r.name then return false end
 c.proposed[d[1]]=nil
 if r.enemy then
  if not qualified36(c,j,h,a) or not landing36(c,j,d[2],d[3]) then return false end
 elseif not wild35(c,h,a) then return false end
 if not openPlot29(d[1]) or not free(c,d[1],d[2],d[3],"animal") then return false end
 c.trace37=j.label.." 移獸 "..r.name..point37(c,h.k).."→"..point37(c,d[1])
 c.verify35={k=h.k,id=r.id,to=d[1],ticks=0,kind="移獸",x=h.x,y=h.y}
 a:SetPostion(d[1],false,true,false,true)
 return true
end
local function fill35(c,j,h)
 local t=c.map.Terrain:GetTerrain(h.k)
 if not t or (j.group=="wonders" and h.leave) or water36(c,j,h,t) then return false end
 c.trace37=j.label.." 填水 "..t.Name..point37(c,h.k)
 c.verify35={k=h.k,ticks=0,kind="填水",x=h.x,y=h.y}
 c.permit35[h.k]=nil
 if j.cx then c.waterPermit37[j.label][h.k]=nil end
 c.map.Terrain:SetTerrain(h.k,"Soil",true,nil,X.g_emThingDir.Down,-1,false)
 return true
end
local function confirm35(c)
 local v=c.verify35
 local done=false
 if v.to then
  local b=at(c,v.to,c.T.Npc)
  local old=at(c,v.k,c.T.Npc)
  done=b and b.IsValid and num(b.ID)==v.id and num(b.Key)==v.to and (not old or num(old.ID)~=v.id)
  if done then c.moved35=c.moved35+1 end
 else
  local t=c.map.Terrain:GetTerrain(v.k)
  done=t and t.Name=="Soil" and t.IsWater==false and num(t.IsFloor)==0 and c.map:CheckGridWalkAble(v.k,true)
  if done then c.filled35=c.filled35+1 end
 end
 if done then c.verify35=nil return end
 v.ticks=v.ticks+1
 if v.ticks>=24 then error("grid change not confirmed") end
 c.now=v.kind.."核對 "..v.ticks.."/24"
end
-- A pending operation is polled, never replayed. The game may refresh its cell index later.
local function reportSite37(c,j,why)
 if j.group=="wonders" then
  c.skips37[#c.skips37+1]=j.label.."("..j.cx..","..j.cy..") "..why
 end
end
local function next37(c,j,why)
 if existing(c,j.unique) then
  c.results37[j.unique]="已佔用"
  return false
 end
 local n=j.try37+1
 local s=j.choices37[n]
 if not s then
  reportSite37(c,j,why) inc(c,why)
  c.results37[j.unique]="略過"
  return false
 end
 local q=wonder37(c,{j.unique,j.label},s.x,s.y)
 q.try37=n q.choices37=j.choices37
 c.work[c.index]=q
 c.now=j.label.." 改試"..n.."/"..#q.choices37.." "..why
 c.results37[j.unique]="試"..n
 c.trace37=nil
 return true
end
local function empty37(c,j)
 if existing(c,j.unique) then return false end
 for _,h in ipairs(j.cells) do
  local l=c.map.Things:GetThingsAtGrid(h.k)
  if not l or num(l.Count)~=0 or virtual(c,h.k) then return false end
  for _,ty in ipairs(c.types) do if at(c,h.k,ty) then return false end end
 end
 return true
end
local function clearOne37(c,j,r)
 local h=r.h
 c.trace37=j.label.." 清障 "..r.name..point37(c,h.k)
 local a=at(c,h.k,c.T.Plant)
 if not a or num(a.ID)~=r.id or a.def.Name~=r.name or
  debris37(c,j,h,a,c.map.Terrain:GetTerrain(h.k))~=r.kind then return false end
 c.cutPermit37[j.label][h.k]=nil
 c.pending37={cut=r,j=j,ticks=0}
 c.mgr:RemoveThing(a,false,false)
 return true
end
local function floorMat38(j)
 if j.hall then return "Item_JadeLeftover" end
 if j.label=="院24" then return "Item_WoodLeftover" end
 for _,a in ipairs(j.parts) do
  if a[2]=="Bed" then return "Item_JadeLeftover" end
  if a[2]=="DanStove" or a[2]=="RefiningCushion" or a[2]=="Building_MagicCushion" then
   return j.parts[1][3]=="Item_LingCrystalBlock" and "Item_LingCrystalLeftover" or "Item_JadeLeftover"
  end
 end
 return "Item_GrayRockLeftover"
end
enqueue38=function(c,j)
 if not c.transplant or j.group~="rooms" or not c.build then return end
 local s=c.pave38
 local dx,dy=j.dx38 or 0,j.dy38 or 0
 for _,a in ipairs(j.parts) do
  if a[2]=="Wall" or a[2]=="Door" then
   local pos=c.g:Key2P(a[1])
   local k=key(c,num(pos[0])+dx,num(pos[1])+dy)
   local b=k and at(c,k,c.T.Building)
   local r=c.roof40
   r.rows[#r.rows+1]={k=k,name=a[2],id=b and b.ID,hall=j.hall,label=j.label,old=j.old40}
  end
 end
 if c.patch40 and j.old40 then return end
 local mat=floorMat38(j)
 local entry=j.cells[1]
 local door=key(c,entry.x+dx,entry.y+dy)
 if door then
  if j.hall then table.insert(s.doors,1,door) else s.doors[#s.doors+1]=door end
 end
 for _,h in ipairs(j.cells) do
  if h.interior31 and not h.pool then
   local k=key(c,h.x+dx,h.y+dy)
   if k then s.q[#s.q+1]={k=k,label=j.label,stuff=mat,name="Floor1"} end
  end
 end
end
local function ground38(c,k,road)
 if virtual(c,k) or at(c,k,c.T.Plant) then return end
 local a=X.AreaMgr.Instance
 if not a or a:CheckArea(k,"Plant") or a:CheckArea(k,"DisciplePlant") or a:CheckArea(k,"LingPlant")
  or a:CheckArea(k,"Breeding") then return end
 local b=at(c,k,c.T.Building)
 if road then
  if b or at(c,k,c.T.Item) or at(c,k,c.T.Npc) or not openPlot29(k)
   or not c.map:CheckGridWalkAble(k,true) then return end
 elseif b and b.BuildingState~=X.g_emBuildingState.Working then return end
 if c.map.Terrain.GetTerrainDataUnit then
  local unit=c.map.Terrain:GetTerrainDataUnit(k)
  if unit and unit.Top and unit.Top.IsFloor==1 then return "keep" end
 end
 local t=c.map.Terrain:GetTerrain(k)
 if t and t.IsWater==false then
  if num(t.IsFloor)==1 then return "keep" end
  if num(t.IsFloor)==0 and ground[t.Name] then return "plain" end
 end
end
local function laid38(c,h)
 local terrain=c.map.Terrain
 local t=terrain:GetTerrain(h.k)
 local ok=t and t.Name==h.name and num(t.IsFloor)==1
 if terrain.GetTerrainDataUnit then
  local unit=terrain:GetTerrainDataUnit(h.k)
  if unit and unit.Top and unit.Top.Name==h.name and num(unit.Top.IsFloor)==1 then ok=true end
  if ok and unit and unit.Stuff==h.stuff then return true end
 end
 return ok and terrain.CheckTerrain and terrain:CheckTerrain(h.k,h.name,h.stuff,X.g_emThingDir.Down)==true
end
local function paveStep38(c)
 local s=c.pave38
 if s.wait then
  local left={}
  for _,h in ipairs(s.wait) do
   if laid38(c,h) then
    if h.road then s.road=s.road+1 else s.tiles=s.tiles+1 end
   else
    c.trace37=h.label.." 鋪地"..point37(c,h.k)
    assert(s.ticks<36,"地板或材質未核實")
    left[#left+1]=h
   end
  end
  if #left>0 then s.wait=left s.ticks=s.ticks+1 return true end
  s.wait=nil c.trace37=nil
 end
 if #s.q==0 then return false end
 if not s.enabled then s.q={} s.unavailable=true return false end
 s.wait={} s.ticks=0
 for i=1,24 do
  local h=table.remove(s.q)
  if not h then break end
  c.trace37=h.label.." 鋪地"..point37(c,h.k)
  local state=ground38(c,h.k,h.road)
  if state=="plain" and c.mgr:GetDef(c.T.Item,h.stuff,false) then
   s.wait[#s.wait+1]=h
   c.map.Terrain:SetTerrain(h.k,h.name,true,h.stuff,X.g_emThingDir.Down,-1,false)
  elseif state~="keep" then s.reserved=s.reserved+1 end
 end
 c.now=c.trace37 or "核對鋪地"
 return true
end
-- Connect only completed doors. A single breadth-first tree shares trunks between paths.
local function roads38(c)
 local s=c.pave38
 if #s.doors<2 or not s.enabled then return end
 local targets,seen,prev,network,queue={},{},{},{},{}
 for _,k in ipairs(s.doors) do targets[k]=true end
 local function visit(x,y,parent)
  if x<c.o+4 or x>c.o+118 or y<c.o+25 or y>c.o+120 then return end
  local k=num(c.g:P2Key(x,y))
  if seen[k] then return end
  seen[k]=true
  if (not c.res[k] or targets[k]) and ground38(c,k,true) then
   prev[k]=parent
   queue[#queue+1]={x,y,k}
  end
 end
 for _,k in ipairs(s.doors) do
  local p=c.g:Key2P(k)
  visit(num(p[0]),num(p[1]),nil)
  if #queue>0 then break end
 end
 local i=1
 while queue[i] do
  local h=queue[i]
  local x,y,k=h[1],h[2],h[3]
  if targets[k] then
   s.linked=s.linked+1
   local u=k
   while u and not network[u] do
    network[u]=true
    s.q[#s.q+1]={k=u,label="石路",stuff="Item_GrayRockLeftover",name="Floor2",road=true}
    u=prev[u]
   end
  end
  visit(x+1,y,k) visit(x-1,y,k) visit(x,y+1,k) visit(x,y-1,k)
  i=i+1
  if i%96==0 then c.now="規劃石路 "..s.linked.."/"..#s.doors coroutine.yield() end
 end
end
local bill38={
 ["Bed|Item_DarksteelBlock"]={Item_DarksteelBlock=8},
 ["Build_TheBigGate|Item_JadeBlock"]={Item_JadeBlock=120},
 ["Building_BigSwordPillar|Item_DarksteelBlock"]={Item_DarksteelBlock=40},
 ["Building_BookShelf_CangJing|Item_LingCrystalBlock"]={Item_LingCrystalBlock=8},
 ["Building_BookShelf|Item_JadeBlock"]={Item_JadeBlock=8},
 ["Building_BookShelf|Item_LingCrystalBlock"]={Item_LingCrystalBlock=8},
 ["Building_ItemShelf|Item_LingCrystalBlock"]={Item_LingCrystalBlock=8},
 ["Building_MagicCushion|Item_LingCrystalBlock"]={Item_LingCrystalBlock=40,Item_LingStone=25},
 ["Building_SacrificialTable|Item_DarksteelBlock"]={Item_DarksteelBlock=10},
 ["Building_Screen1|Item_JadeBlock"]={Item_JadeBlock=8},
 ["Building_SmallVase|Item_JadeBlock"]={Item_JadeBlock=4},
 ["Building_SmallVase|Item_LingCrystalBlock"]={Item_LingCrystalBlock=4},
 ["Building_StoneLion|Item_JadeBlock"]={Item_JadeBlock=24},
 ["Building_StoneLion|Item_LingCrystalBlock"]={Item_LingCrystalBlock=24},
 ["CageShelf|Item_DarksteelBlock"]={Item_DarksteelBlock=12},
 ["CalligraphyTable|Item_DarksteelBlock"]={Item_DarksteelBlock=8},
 ["DanStove|Item_DarksteelBlock"]={Item_DarksteelBlock=20},
 ["Door|Item_JadeBlock"]={Item_JadeBlock=4},
 ["Door|Item_LingCrystalBlock"]={Item_LingCrystalBlock=4},
 ["FengShui|Item_DarksteelBlock"]={Item_DarksteelBlock=16},
 ["GoTable|Item_DarksteelBlock"]={Item_DarksteelBlock=4},
 ["GuzhengTable|Item_DarksteelBlock"]={Item_DarksteelBlock=8},
 ["HandWorkTable|Item_DarksteelBlock"]={Item_DarksteelBlock=8},
 ["Kitchen|Item_DarksteelBlock"]={Item_DarksteelBlock=8},
 ["MedicineTable|Item_DarksteelBlock"]={Item_DarksteelBlock=8},
 ["RefiningCushion|Item_DarksteelBlock"]={Item_DarksteelBlock=20},
 ["StoneMaker|Item_DarksteelBlock"]={Item_DarksteelBlock=16},
 ["StreetLight|Item_JadeBlock"]={Item_JadeBlock=10},
 ["StreetLight|Item_LingCrystalBlock"]={Item_LingCrystalBlock=10},
 ["Table|Item_DarksteelBlock"]={Item_DarksteelBlock=4},
 ["Wall|Item_JadeBlock"]={Item_JadeBlock=2},
 ["Wall|Item_LingCrystalBlock"]={Item_LingCrystalBlock=2},
}
-- Snapshot values, never keep a reference to a mutable C# array.
local function read38(w,n)
 local count=num(w:GetItemCount(n))
 local arr=w:GetItemData(n)
 if not arr then return {count=count,len=0} end
 local len=num(arr.Length)
 assert(len>=2 and len<=16)
 local v={count=count,len=len}
 for i=0,len-1 do v[i]=num(arr[i]) end
 return v
end
local function receipt38(c,a)
 local cost=bill38[a[2].."|"..(a[3] or "-")]
 if not cost then return end
 local accessible,w=pcall(function() return X.World.Instance.Warehouse end)
 if not accessible or not w then c.unread38=true return end
 local before={}
 for name in pairs(cost) do
  local ok,v=pcall(read38,w,name)
  if ok then before[name]=v else c.unread38=true c.diff38=c.diff38 or ("未讀到 "..name) end
 end
 return {before=before,cost=cost,w=w}
end
local function settle38(c,t,done)
 if not t then return end
 if not done then c.unread38=true return end
 -- Compare within ONE synchronous placement only. No comparison across game ticks.
 for name,b in pairs(t.before) do
  local ok,z=pcall(read38,t.w,name)
  if not ok or (b.len~=0 and b.len~=z.len) then c.unread38=true
  else
   local changed,amount,slot=0,0
   for i=0,z.len-1 do
    local d=z[i]-(b[i] or 0)
    if d~=0 then changed=changed+1 amount=d slot=i end
   end
   local cost=t.cost[name]
   if changed==0 and z.count==b.count then
    c.clean38=c.clean38+1
   elseif changed==1 and amount>0 and (amount==cost or amount==2*cost)
    and z[slot]>=amount and (z.count==b.count or z.count==b.count-amount)
    and (not c.needSlot38 or slot==c.needSlot38) and t.w.RemoveItemNeed then
    c.trace37="核對新增需求 "..name.." +"..amount
    t.w:RemoveItemNeed(amount,name)
    local after=read38(t.w,name)
    assert(after.count==b.count and (after.len==z.len or after.len==b.len),"材料需求回讀不符")
    for i=0,math.max(after.len,b.len)-1 do
     assert((after[i] or 0)==(b[i] or 0),"材料欄回讀不符")
    end
    c.needSlot38=slot
    c.refund38=c.refund38+amount
   else
    c.unread38=true
    c.diff38=c.diff38 or name.." "..changed.."欄 Δ"..amount
   end
  end
 end
end

local function completed37(c,j)
 enqueue38(c,j)
 if j.label=="院44" then
  for _,part in ipairs(j.parts) do if part[2]=="Door" then
   c.room41=(j.delta31 and ("移位("..j.delta31..")") or "原位").." 門"..point37(c,part[1])
  end end
 end
 if j.retry40 then c.saved40=c.saved40+1 end
 if j.cx then
  c.results37[j.unique]=(j.try37>1 and "改建" or "成").."("..j.cx..","..j.cy..")"
 end
 c.done=c.done+1
 c.built37[j.group]=c.built37[j.group]+1
 c.trace37=nil
end
local function moved37(c,v)
 local r=v.r
 local a=r.a
 local b=at(c,r.dest[1],v.ty)
 if not (b and b.IsValid and a.IsValid and num(a.Key)==r.dest[1] and num(b.Key)==r.dest[1]
  and num(b.ID)==r.id and num(a.ID)==r.id and num(b.Count)==r.n and b.def.Name==r.name) then return false end
 local prev=at(c,r.k,v.ty)
 if prev and num(prev.ID)==r.id then return false end
 local old=c.map.Things:GetThingsAtGrid(r.k)
 if old then for i=0,num(old.Count)-1 do if num(old[i].ID)==r.id then return false end end end
 return true
end
-- Only an order of ThingsBag.emBegType.Build (1) is construction material.
-- MakeItem (2) and Drive (3) belong to the working production building.
local function requests39(b)
 local bag=b.Bag
 if not bag then return nil end
 local list=bag.m_lisGetingList
 local jobs={}
 if not list then return nil end
 local n=num(list.Count)
 local other=false
 for i=0,n-1 do
  local r=assert(list[i])
  local ty=r.begtype
  local build=ty==1 or tostring(ty)=="Build" or
   (X.ThingsBag and X.ThingsBag.emBegType and ty~=nil and ty==X.ThingsBag.emBegType.Build)
  if build then
   local task=num(r.TaskID)
   if r.OwnerID and r.OwnerID>0 and r.OwnerID~=b.ID then return nil end
   jobs[#jobs+1]={ty=ty,id=task}
  elseif ty==nil then return nil
  else other=true end
 end
 return jobs,other
end
local function inspect39(b)
 local ok,jobs,other=pcall(requests39,b)
 if not ok or not jobs then return "unknown" end
 if #jobs>0 then return "waiting" end
 -- Never erase the display text to simulate completion.
 local msg=b.WaittingItem
 if not other and type(msg)=="string" and msg:find("%S") then return "text" end
 return "clear"
end
local function same39(a,b)
 return a and b and (a==b or (a.ID and b.ID and a.ID==b.ID and a.ID>0))
end
-- The gate's empty centre is not a pillar. Match the returned object against
-- the registry or an occupied cell of its actual footprint, never by name alone.
local function gate39(c,v,b)
 local function accepts(q)
  return q and q.IsValid and q.def and q.def.Name=="Build_TheBigGate" and
   v.j.seen[num(q.Key)] and (b and same39(q,b) or not b and num(q.Key)==v.j.parts[v.i][1])
 end
 local list=c.map.Things:FindBuildingForName("Build_TheBigGate")
 if list then for i=0,num(list.Count)-1 do
  local q=list[i]
  if accepts(q) then return q end
 end end
 for _,h in ipairs(v.j.cells) do
  local q=at(c,h.k,c.T.Building)
  if accepts(q) then return q end
 end
end
local function building37(c,v)
 local a=v.j.parts[v.i]
 local k,name=a[1],a[2]
 local gate=name=="Build_TheBigGate"
 local b=v.b
 if b then
  if b.IsValid==false or not b.def or b.def.Name~=name or
   (num(b.Key)~=k and not (gate and v.j.seen[num(b.Key)])) then return false end
  if b.BuildingState~=X.g_emBuildingState.Working and not v.sent then
   v.sent=true
   c.trace37="完工 "..v.desc
   b:BuildFinish(true,false)
  end
 end
 c.trace37="核對建築 "..v.desc
 local placed=at(c,k,c.T.Building)
 if gate then placed=gate39(c,v,b) end
 if not b then
  if placed or virtual(c,k) or (v.j.unique and existing(c,name)) then v.seen=true end
  b=placed
 end
 if not placed or not placed.IsValid or placed.def.Name~=name or
  (num(placed.Key)~=k and not gate) or not same39(placed,b) then return false end
 if b.BuildingState~=X.g_emBuildingState.Working or placed.BuildingState~=X.g_emBuildingState.Working then return false end
 v.verified=b
 return true
end
local function clearBuild39(b)
 local jobs=requests39(b)
 if not jobs then return false end
 if #jobs>0 then
  local bag=b.Bag
  if bag.m_lisItems and num(bag.m_lisItems.Count)>0 then return false end
  local remaining=jobs
  -- Some builds remove all matching entries at once. Only continue on a strict decrease.
  while #remaining>0 do
   if b.IsValid~=true or b.BuildingState~=X.g_emBuildingState.Working then return false end
   local r=remaining[1]
   bag:RemoveBeg(r.ty,r.id)
   local after=requests39(b)
   if not after or #after>=#remaining then return false end
   remaining=after
  end
 end
 return true,#jobs
end
local function tile40(c,h,write)
 local b=h.k and at(c,h.k,c.T.Building)
 if not (h.id and b and b.ID==h.id and b.IsValid and b.def.Name==h.name and num(b.Key)==h.k
   and b.BuildingState==X.g_emBuildingState.Working and not virtual(c,h.k)) then return false end
 local def,stuff=target41(h)
 local d,s=b.RoofDef,b.RoofStuff
 local match=d==def and s==stuff
 if write then
  if not match then
   local occupied=(d and d~="") or (s and s~="")
   local snap=c.snap41[h.k]
   -- A fresh ID observed at placement cannot be a roof inherited from the save.
   local fresh=c.fresh41[h.k]
   local ours=not h.old and fresh and fresh.id==h.id and
    ((fresh.d==d and fresh.s==s) or (c.align41 and (not fresh.d or fresh.d=="") and (not fresh.s or fresh.s=="")))
   local permitted=c.align41 and h.old and snap and snap.id==h.id and snap.d==d and
     snap.s==s and snap.label==h.label and snap.name==h.name
   if h.old and snap and (snap.id~=h.id or snap.d~=d or snap.s~=s) then
    h.keep41=true
    return d and d~="" and "kept" or false
   end
   if occupied and not (ours or permitted) then
    h.keep41=true
    return d and d~="" and "kept" or false
   end
   if not b.ShowRoof or not c.mgr:GetDef(c.T.Building,def,false) or
     not c.mgr:GetDef(c.T.Item,stuff,false) then return false end
   local ok=pcall(function()
    b.RoofStuff=stuff
    b.RoofDef=def
    b:ShowRoof()
    assert(b.RoofDef==def and b.RoofStuff==stuff)
   end)
   if not ok then
    pcall(function() b.RoofStuff=s b.RoofDef=d b:ShowRoof() end)
    return false
   end
   h.changed41=occupied and true or false
   h.added=not occupied
  elseif b.ShowRoof then b:ShowRoof() else return false end
  return true
 end
 if match then return "ok" end
 if h.keep41 and d and d~="" then
  local r=c.roof40
  local tag=(h.name=="Wall" and "牆" or "門")
  r[tag]=(r[tag] or 0)+1
  local function name(v)
   if not v or v=="" then return "空" end
   return tostring(v):gsub("^Item_",""):gsub("[^%w_]",""):sub(1,22)
  end
  if not r.sample41 then r.sample41=tag.." "..name(d).."/"..name(s) end
  return "kept"
 end
 return false
end
local function roofs40(c)
 local r=c.roof40
 if r.done or #r.rows==0 then return false end
 if r.pause>0 then r.pause=r.pause-1 c.now="等候房間更新" return true end
 for i=r.index,math.min(#r.rows,r.index+31) do
  local h=r.rows[i]
  local ok,code=pcall(tile40,c,h,not r.verify)
  if r.verify then
   if not ok or not code or h.failed then
    c.q39.roofFail=c.q39.roofFail+1
    r.first=r.first or h.label..(h.k and point37(c,h.k) or "")
   elseif code=="kept" then r.kept=r.kept+1
   else
    c.q39.roof=c.q39.roof+1
    if h.added then r.added=r.added+1 end
    if h.changed41 then r.changed41=(r.changed41 or 0)+1 end
   end
  else h.failed=not ok or not code end
  r.index=i+1
 end
 c.now=(r.verify and "回讀屋頂 " or "檢查並補頂 ")..(r.index-1).."/"..#r.rows
 if r.index>#r.rows then
  if r.verify then r.done=true else r.verify=true r.pause=12 r.index=1 end
 end
 return true
end
record39=function(c,b,desc)
 local s=c.q39
 if not b or not b.ID then s.unknown=s.unknown+1 return end
 if s.ids[b.ID] then return end
 s.ids[b.ID]=true
 s.rows[#s.rows+1]={b=b,id=b.ID,key=b.Key,name=b.def.Name,desc=desc}
end
local function account39(c,v,receipt)
 local b=v.verified
 local s=c.q39
 record39(c,b,v.desc)
 if c.transplant and v.b and v.j.group=="rooms" and (b.def.Name=="Wall" or b.def.Name=="Door") then
  pcall(function() c.fresh41[num(b.Key)]={id=b.ID,d=b.RoofDef,s=b.RoofStuff} end)
 end
 if not v.b then c.unread38=true return end
 c.trace37="建造待料 "..v.desc
 local ok,empty,n=pcall(clearBuild39,b)
 if ok and empty then
  s.removed=s.removed+n
  -- RemoveBeg can update the warehouse itself. Only reconcile what remains.
  if receipt then settle38(c,receipt,true) end
 else
  c.unread38=true
  s.issue=s.issue or v.desc
 end

 c.trace37=nil
end
local function audit39(c)
 local s=c.q39
 if #s.rows==0 then return false end
 if s.delay>0 then
  s.delay=s.delay-1 c.now="等候材料更新 "..s.delay
  return true
 end
 for i=s.index,math.min(#s.rows,s.index+31) do
  local r=s.rows[i]
  local ok,state=pcall(function()
   local b=r.b
   if not b.IsValid or b.ID~=r.id or b.Key~=r.key or b.def.Name~=r.name or
    b.BuildingState~=X.g_emBuildingState.Working then return "unknown" end
   return inspect39(b)
  end)
  if not ok then state="unknown" end
  if state~="clear" then
   s[state]=s[state]+1
   s.sample=s.sample or r.desc
  end
  s.index=i+1
 end
 c.now="竣工驗收 "..(s.index-1).."/"..#s.rows
 return s.index<=#s.rows
end
-- Workstations: do not call BuildFinish twice or replace a player's machines.
local stations41={
 {"HandWorkTable","手工桌"},{"StoneMaker","石匠台"},{"MedicineTable","製藥桌"},{"Kitchen","廚房"},
 {"WorkPlace","手工點"},{"MaterialWorkPlace","加工台"},{"Furnace","熔爐"},
 {"WeaponMaker","鍛造台"},{"TailorTable","裁縫台"},{"TextileTable","織布台"},{"MillStone","石磨"}
}
local function workshopType41(name)
 for _,v in ipairs(stations41) do if v[1]==name then return v[2] end end
end
local function place41(c,a)
 local mgr=c.mgr
 local k,name=a[1],a[2]
 if name=="LingShu" or name=="Building_OuterWorld" or name=="Building_DiMu" then
  return mgr:AddBuildingThing(k,name,c.map,a[3],a[4])
 end
 local player=assert(X.Fight.g_emFightCamp.Player)
 local game=CS.GameMain.Instance
 local old=game.QuickBuild
 assert(type(old)=="boolean","未能讀取速建設定")
 -- Never retry an overload after entering the native placement call.
 local ok,b=pcall(function()
  if not old then game.QuickBuild=true end
  assert(game.QuickBuild,"無法啟動速建")
  return mgr:AddBuildingThing(k,name,c.map,a[3],a[4],player,nil,false)
 end)
 if not old then game.QuickBuild=old end
 assert(game.QuickBuild==old,"未能還原速建設定")
 if not ok then error(b) end
 return b
end
function M:Place42(k,name,map,stuff,dir,owner)
 assert(not self.remodel65 or self.remodel65==owner)
 assert(not self.repair42 and not self.active and map==X.World.Instance.map)
 self.plan42=nil
 return place41({mgr=X.ThingMgr.Instance,map=map},{k,name,stuff,dir})
end
local function live41(w,r)
 local t=w.map.Things:GetThingAtGrid(r.k,X.g_emThingType.Building)
 if not t or not t.IsValid or not r.id or r.id<=0 or t.ID~=r.id or t.Key~=r.k or t.def.Name~=r.name then return nil,"位置失配" end
 if t.BuildingState~=X.g_emBuildingState.Working then return nil,"未運作" end
 if t.IsPlayerThing~=true then
  local ok,neutral=pcall(function() return t.Camp~=nil and t.Camp==X.Fight.g_emFightCamp.None end)
  return nil,ok and neutral and "中立，請查歸屬" or (t.IsPlayerThing==false and "非本門" or "歸屬待核")
 end
 if t.CheckCommandSingle and t:CheckCommandSingle("Build",false) then return nil,"仍有建造單" end
 local pm=t.ProduceMachine
 if not pm then return nil,"未讀到生產組件" end
 local menu,queue=pm.m_lisProduceMenu,pm.m_lisProduceList
 if not menu or not queue then return nil,"配方或隊列未讀到" end
 return {b=t,pm=pm,menu=menu,queue=queue,n=num(menu.Count),q=num(queue.Count)}
end
local function get41(w,r)
 local ok,x,why=pcall(live41,w,r)
 if not ok then return nil,"介面未讀到" end
 return x,why
end
local function workList41(map)
 local w={map=map,rows={},idx=1,page=0}
 local seen={}
 for _,kind in ipairs(stations41) do
  local rows={}
  local found,list=pcall(function() return map.Things:FindBuildingForName(kind[1]) end)
  if found and list then for i=0,num(list.Count)-1 do
   local b=list[i]
   if b and b.IsValid and b.ID and not seen[b.ID] and b.def.Name==kind[1] then
    seen[b.ID]=true
    local p=X.GridMgr.Inst:Key2P(num(b.Key))
    local ok,material=pcall(function() return b.StuffDef and b.StuffDef.Name end)
    local prefix=ok and ({Item_DarksteelBlock="玄鐵",Item_RoughWoodBlock="木",Item_JadeBlock="玉"})[material] or ""
    rows[#rows+1]={k=b.Key,id=b.ID,name=kind[1],title=prefix..kind[2].."("..num(p[0])..","..num(p[1])..")"}
   end
  end end
  table.sort(rows,function(a,b) return a.k<b.k end)
  for _,r in ipairs(rows) do w.rows[#w.rows+1]=r end
 end
 return w
end
local function recipe41(x,i)
 if not i or i<0 or i>=x.n then return end
 local recipe=x.menu[i]
 if not recipe or type(recipe.name)~="string" or recipe.name=="" then return end
 local def=recipe.thingDef
 local title=(def and def.ThingName) or recipe.name
 if type(title)~="string" or title=="" then title=recipe.name end
 return {key=recipe.name,title=title:gsub("[<>%c]"," "),product=def and def.Name,index=i}
end
local function page41(w)
 w.pending=nil w.options={}
 local r=w.rows[w.idx]
 local x,why=get41(w,r)
 if not x then return r.title.." "..why end
 if x.n==0 then return r.title.." 配方0 隊列"..x.q end
 w.page=w.page%math.ceil(x.n/4)
 local out={r.title.." 隊列"..x.q,"配方頁 "..(w.page+1).."/"..math.ceil(x.n/4)}
 for i=1,4 do
  local v=recipe41(x,w.page*4+i-1)
  if v then
   w.options[i]=v
   out[#out+1]=i.." "..v.title
  end
 end
 out[#out+1]="先選編號，核對後再確認一單。"
 return table.concat(out,"\n")
end
local function request41(w,r,slot)
 local x,why=get41(w,r)
 local old=w.pending
 w.pending=nil
 if not x then return r.title.." "..why end
 local v=slot and w.options and w.options[slot] or nil
 if slot==nil then v=old and old.v end
 if not v then return "請先查看配方，選擇有效編號。" end
 local cur=recipe41(x,v.index)
 if not cur or v.key~=cur.key or v.title~=cur.title or v.product~=cur.product then
  w.options=nil return "配方已變，請重新查看。"
 end
 local matches=0
 for i=0,x.n-1 do
  if x.menu[i] and x.menu[i].name==v.key then matches=matches+1 end
 end
 if matches~=1 then return "同名配方無法區分，請使用原版生產。" end
 if slot then
  w.pending={v=v,id=r.id,q=x.q}
  return r.title.."\n"..v.title.."（"..v.key:gsub("[<>%c]"," ").."）\n未下單。確認後按遊戲預設材料加入一單。"
 end
 w.options=nil
 if r.id~=old.id or x.q~=old.q or not x.pm.AddTask then return "工作台或隊列有變，未下單。" end
 local ok,task=pcall(function() return x.pm:AddTask(v.key) end)
 if ok and task then
  local after=get41(w,r)
  if after and after.q==x.q+1 then
   for i=0,after.q-1 do
    local t=after.queue[i]
    if t and t.name==v.key and (t==task or (task.ID and task.ID==t.ID)) then
     return r.title.." 已加入一單 "..v.title.."，隊列"..after.q.."。請查看備料和進度。"
    end
   end
  end
 end
 return "加入結果未核實。請先查隊列，勿重複下單。"
end
function M:Workshop41(op)
 if self.remodel65 then return "請先等逐格改建完成。" end
 if self.active or self.repair42 then return "請先等營造結束。" end
 local map=X.World.Instance.map
 if not home(map) then self.work41=nil return "未確認無極在場。" end
 if op=="native" then
  self.work41=nil
  local ok=pcall(function() CS.Wnd_GameMain.Instance:ProducePanelOpen() end)
  if ok then return "已請求開啟原版生產。若未顯示，請用工坊查詢。" end
  return "此版未能開啟原版生產，請用工坊查詢。"
 end
 local w=self.work41
 if op=="scan" or not w or w.map~=map then
  self.work41=nil
  w=workList41(map)
  self.work41=w
  if op~="scan" and op~="show" then return "請先查工坊，再選配方。" end
 end
 if #w.rows==0 then return "未找到可查詢的工坊。" end
 if op=="scan" then
  local out={"共"..#w.rows.."座，首選 "..w.rows[1].title}
  for i=1,math.min(8,#w.rows) do
   local r=w.rows[i]
   local x,why=get41(w,r)
   out[#out+1]=r.title.." "..(x and ("配方"..x.n.." 隊列"..x.q) or why)
  end
  return table.concat(out,"\n")
 end
 if op=="station" then w.idx=w.idx%#w.rows+1 w.page=0
 elseif op=="page" then w.page=w.page+1
 elseif op=="confirm" then return request41(w,w.rows[w.idx])
 elseif op:match("^[1-4]$") then return request41(w,w.rows[w.idx],tonumber(op))
 elseif op~="show" then w.pending=nil return "已取消選擇，沒有下單。" end
 return page41(w)
end

local function parts37(c,j,first)
 for i=first,#j.parts do
  local a=j.parts[i]
  local k=a[1]
  local desc=j.label.." "..a[2]..point37(c,k)
  c.trace37="建造 "..desc
  if at(c,k,c.T.Building) or at(c,k,c.T.Npc) or virtual(c,k) then
   if j.group=="wonders" then
    return not next37(c,j,"落點被佔")
   end
   error("building site occupied")
  end
  if first>1 then
   -- A delayed completion crossed a tick. Do not build through new occupants.
   assert(not at(c,k,c.T.Item) and not at(c,k,c.T.Plant) and not unsafe(c,j),"site changed during build")
  end
  local v={j=j,i=i,desc=desc,ticks=0}
  c.pending37=v
  local receipt=receipt38(c,a)
  v.b=place41(c,a)
  local done=building37(c,v)
  if not done then
   if receipt then c.unread38=true end
   return false
  end
  account39(c,v,receipt)
  c.pending37=nil
  c.pieces=c.pieces+1
 end
 completed37(c,j)
 return true
end
local function confirm37(c)
 local v=c.pending37
 v.ticks=v.ticks+1
 if v.cut then
  local r=v.cut
  local freeNow=not at(c,r.k,c.T.Plant)
  local l=c.map.Things:GetThingsAtGrid(r.k)
  if l then for i=0,num(l.Count)-1 do if num(l[i].ID)==r.id then freeNow=false end end end
  if freeNow and c.map:CheckGridWalkAble(r.k,true) then
   c.used[r.kind]=c.used[r.kind]+1
   c.pending37=nil c.trace37=nil
   return
  end
  if v.ticks>=36 then error("清障後佔位或通行未核實") end
 elseif v.r then
  if moved37(c,v) then
   if v.r.dest.sw31 then
    c.cursor37=c.cursor37 or {}
    c.cursor37[v.r.dest.slot37]=v.r.dest.next37
   end
   c.used[v.r.kind]=c.used[v.r.kind]+1
   c.pending37=nil c.trace37=nil
   return
  end
  if v.ticks>=36 then error("移動後原格或落點未核實") end
 else
  if building37(c,v) then
   account39(c,v,nil)
   c.pieces=c.pieces+1
   c.pending37=nil
   if v.i<#v.j.parts then danger(c) end
   if parts37(c,v.j,v.i+1) then c.index=c.index+1 end
   return
  end
  if v.ticks>=36 then
   local a=v.j.parts[v.i]
   if v.j.group=="wonders" and not v.b and not v.seen then
    if empty37(c,v.j) then
     c.pending37=nil c.trace37=nil
     if not next37(c,v.j,"未生成") then c.index=c.index+1 end
     return
    end
   end
   if a[2]=="Build_TheBigGate" or a[2]=="Building_BigSwordPillar" then
    -- Unique standalone group, never retry an uncertain placement.
    c.q39.special=v.j.label..point37(c,a[1])
    c.q39.unknown=c.q39.unknown+1
    c.pending37=nil c.trace37=nil c.index=c.index+1
    return
   end
   error("未能核實建築位置或完工狀態")
  end
 end
 c.now=c.trace37.." 等候"..v.ticks.."/36"
end
local function perform(c,j,p)
 assert(#p.rock==0 and #(p.water or {})==0 and #(p.animal or {})==0)
 for _,kind in ipairs({"tree","item","grass"}) do
  for _,r in ipairs(p[kind]) do
   move(c,r)
   if c.pending37 then return false end
  end
 end
 if c.clear then c.done=c.done+1 return true end
 c.trace37="建前複查 "..j.label..point37(c,j.parts[1][1])
 local after,reason=check(c,j)
 if not after or #after.tree+#after.item+#after.grass+#after.rock+#after.water+#after.animal>0 then
  if j.group=="wonders" then
   return not next37(c,j,reason or "佔位有變")
  end
  error(reason or "建前佔位有變")
 end
 return parts37(c,j,1)
end
-- Explicitly previewed fixed footprints only. No changes to terrain, mine jobs or construction.
local function spot27(c,h)
 -- A bounded search beyond the footprint, with a two-cell buffer from the next work area.
 for radius=4,25 do
  for offset=0,8*radius-1 do
   local side=math.floor(offset/(radius*2))
   local d=offset%(2*radius)-radius
   local x=h.x+({d,radius,-d,-radius})[side+1]
   local y=h.y+({-radius,d,radius,-d})[side+1]
   local k=key(c,x,y)
   if k and x>=2 and y>=2 and x<c.n-2 and y<c.n-2 and not c.buffer[x*c.n+y] and not c.dest[k]
    and free(c,k,x,y,"animal") and freeArea27(k) then
    c.dest[k]=true
    return {k=k,x=x,y=y}
   end
  end
  if radius%4==0 then coroutine.yield() end
 end
end
-- Separate clearance opt-in. Only known natural rocks, wild vegetation and intact cargo.
local ore29={SilverOre="寒晶",CopperOre="火銅",IronOre="鐵",RockJade="玉岩",
 RockCinnabar="朱砂",RockMarble="大理岩",Darksteel="玄鐵",RockLing="靈石",LingStone="靈脈"}
local function note29(c,h,a,why)
 local s=a and sample(h,a).where or ("("..h.x..","..h.y..")")
 c.notes[#c.notes+1]=s.." "..why
end
local function details29()
 local d=M.details29
 if not d or d.map~=X.World.Instance.map then return "請先執行①預覽清場並等候完成。" end
 if #d.lines==0 then return "本次沒有保留或略過的障礙。" end
 local per=5
 local pages=math.ceil(#d.lines/per)
 local first=d.page*per+1
 local msg="清場明細 "..(d.page+1).."/"..pages.." · 再按翻頁\n"
 d.page=(d.page+1)%pages
 return msg..table.concat(d.lines,"\n",first,math.min(first+per-1,#d.lines))
end
-- A separate, opt-in list for the fixed work area. This never broadens the old clearance list.
local function single32(c,k,a)
 local list=c.map.Things:GetThingsAtGrid(k)
 return list and num(list.Count)==1 and num(list[0].ID)==num(a.ID)
end
local function class32(c,h,a)
 local k=h.k
 if not c.zone[k] or not a or not a.IsValid or a.ThingType~=c.T.Plant or num(a.Key)~=k or num(a.Count)~=1 then return nil,"資料不符" end
 if a.AtRoom then return nil,"房間內" end
 if locked(a) then return nil,"使用中" end
 if a.InYunYang~=false then return nil,"蘊養標記或未知" end
 if a.areaLingPlant then return nil,"靈植區" end
 if a.bLingPlant~=false then return nil,"靈植標記或未知" end
 if type(a.IsPlayerThing)~="boolean" or type(a.GlowPlant)~="boolean" then return nil,"標記未核實" end
 if at(c,k,c.T.Npc) then return nil,"佔位" end
 if at(c,k,c.T.Item) then return nil,"同格物資" end
 if not safe27(c,h) then return nil,"保護區或地表" end
 if not single32(c,k,a) then return nil,"同格其他物件" end
 local n=a.def.Name
 if n=="Box_Cargo" and matches(a,"Object") and not a.IsPlayerThing and not a.GlowPlant then return "box" end
 local kind=high27[n] and "HighPlant" or ((low27[n] or wild[n]) and "LowPlant")
 if not kind or not matches(a,kind) then return nil,"非清障目標" end
 -- In unzoned wilderness ownership/glow alone does not establish a cultivated plant.
 return "flora",(a.IsPlayerThing and "歸屬標記" or "")..(a.GlowPlant and "發光標記" or "")
end
local function plan32(c,h,a)
 local id=num(a.ID)
 if c.seen32[id] then return end
 local ok,kind,why=pcall(class32,c,h,a)
 if not ok then note29(c,h,a,"資料未核實") return end
 if not kind then
  if why~="非清障目標" then note29(c,h,a,"留 "..why) end
  return
 end
 local r={name=a.def.Name,h=h,id=id,kind=kind,owned=a.IsPlayerThing,glow=a.GlowPlant}
 c.seen32[id]=true
 if kind=="box" then
  c.boxes32[#c.boxes32+1]=r
  note29(c,h,a,"原地永久清箱")
 else
  c.plants32[#c.plants32+1]=r
  if why~="" then c.flags32=c.flags32+1 note29(c,h,a,"清 "..why) end
 end
end
local function class29(c,h,a)
 local k=h.k
 if not c.zone[k] or not a.IsValid or a.ThingType~=c.T.Plant or num(a.Key)~=k or num(a.Count)~=1 then return nil,"資料不符" end
 if a.IsPlayerThing~=false or a.AtRoom then return nil,"有歸屬或房間" end
 if a.bLingPlant~=false or a.areaLingPlant or a.InYunYang~=false or a.GlowPlant~=false then return nil,"靈植或特殊狀態" end
 if locked(a) then return nil,"使用中" end
 if not safe27(c,h) then return nil,"地表或保護區" end
 local n=a.def.Name
 if plant27(a) then return "flora" end
 if n=="Box_Cargo" and matches(a,"Object") then return "box" end
 if n=="Box_Corpse" then return nil,"殘骸原位保留" end
 if not (rockKind(a) or (ore29[n] and matches(a,"Mine"))) then return nil,"未列入清場" end
 local t=c.map.Terrain:GetTerrain(k)
 if h.pool or not (ground[t.Name] or t.Name=="Mud" or t.Name=="WetLand") then return nil,"保護地表" end
 if n~="LittleRock" then
  if a:CheckCommandSingle("Mine") then return nil,"已標記採礦" end
  for u=h.x-1,h.x+1 do for v=h.y-1,h.y+1 do
   local q=key(c,u,v)
   if not q or virtual(c,q) or at(c,q,c.T.Building) then return nil,"鄰接建築" end
  end end
 end
 return ore29[n] and "ore" or "rock"
end
local function inspect29(c,h,seen,again)
 local k=h.k
 local p=at(c,k,c.T.Plant)
 local a=at(c,k,c.T.Npc)
 if not p and not a then return end
 if at(c,k,c.T.Item) then
  if p then note29(c,h,p,"同格物資") end
  return
 end
 if a then
  local ok,w=pcall(valid27,c,h,a,true)
  if not ok then c.unknown=c.unknown+1 end
  local id=num(a.ID)
  if ok and w and not seen[id] then
   local good,open=pcall(safe27,c,h)
   if not good then c.unknown=c.unknown+1 end
   if good and open then
    local d=spot27(c,h)
    if d then
     c.animals[#c.animals+1]={id=id,h=h,ref=a,to=d,name=a.Race.Name}
     seen[id]=true
    else c.noSpace=c.noSpace+1 end
   end
  end
  if not seen[id] then
   if again then again[#again+1]=h elseif p then note29(c,h,p,"人物動物佔位") end
   return
  end
 end
 if not p or seen[num(p.ID)] then return end
 if not a and not c.keepPreview34 then plan32(c,h,p) end
 local ok,kind,why=pcall(class29,c,h,p)
 if not ok then c.unknown=c.unknown+1 note29(c,h,p,"讀取異常") return end
 if not kind then
  if why=="使用中" and again then again[#again+1]=h elseif c.keepPreview34 then note29(c,h,p,"留 "..why) end
  return
 end
 local name=p.def.Name
 local r={name=name,h=h,id=num(p.ID),kind=kind}
 if kind=="box" then
  seen[r.id]=true
  c.planned.box=c.planned.box+1
  if c.keepPreview34 then note29(c,h,p,"原位保留") end
  return
 end
 c.flora[#c.flora+1]=r
 seen[r.id]=true
 c.species[name]=(c.species[name] or 0)+1
 c.planned[kind]=c.planned[kind]+1
 if kind=="ore" and c.hallGrid[k] then
  c.hallCount=c.hallCount+1
  c.firstOre=c.firstOre or (ore29[name].."("..h.x..","..h.y..")")
 end
end
local function scan29(c,cells)
 local seen,again={},{}
 for i,h in ipairs(cells) do
  if i%32==0 then c.now="查施工格 "..i.."/"..#cells coroutine.yield() end
  inspect29(c,h,seen,again)
 end
 for pass=1,2 do
  if #again==0 then break end
  c.now="複查佔位 "..pass.."/2"
  for i=1,12 do coroutine.yield() end
  local nextList={}
  danger(c)
  for i,h in ipairs(again) do
   if i%24==0 then coroutine.yield() end
   inspect29(c,h,seen,pass==1 and nextList or nil)
  end
  again=nextList
 end
 M.details29=not c.keepPreview34 and {map=c.map,lines=c.notes,page=0} or nil
end
local function target30(c,r,stage)
 c.stage30=stage
 c.subject30=r and (r.name.."("..r.h.x..","..r.h.y..")") or ""
end
local function report29(c)
 if c.failure30 then return c.failure30 end
 if c.build then
  local n=c.actual
  local out={c.mode30,c.now,
   "已移獸"..c.moved.." 清植物"..n.flora.." 岩"..n.rock.." 礦"..n.ore.." 略過"..c.skipped}
  if c.fast32 then
   out[3]="清植物"..n.flora.." 清箱"..c.deleted32.." 略過"..c.skipped
  end
  if c.wait30 then out[#out+1]="核對 "..c.subject30 end
  if c.noBoxes30 then out[#out+1]="本次保留貨箱"..c.planned.box end
  return table.concat(out,"\n")
 end
 local out={c.keepPreview34 and "保箱清場 · 48院及8組" or "施工區清場 · 48院及8組",c.now}
 if c.scanned then
  local p=c.planned
  if not c.keepPreview34 then
   out[#out+1]="清植物"..#c.plants32.."（標記"..c.flags32.."）清箱"..#c.boxes32
   if #c.plants32+#c.boxes32>0 then
    out[#out+1]="回仙宮營造②查看明細或確認永久清除。"
    out[#out+1]="原地清箱，不搬箱、不掉物。"
   else out[#out+1]="沒有可清目標。可回仙宮營造③預覽全宮。" end
   if c.unknown>0 then out[#out+1]="讀取異常"..c.unknown end
   return table.concat(out,"\n")
  end
  out[#out+1]="移野獸"..#c.animals.." 留箱"..p.box.." 清植物"..p.flora.." 岩"..p.rock
  local kinds={}
  for n,label in pairs(ore29) do
   if c.species[n] then kinds[#kinds+1]=label..c.species[n] end
  end
  table.sort(kinds)
  out[#out+1]="清礦"..p.ore.." "..table.concat(kinds," ")
  out[#out+1]="正殿礦"..c.hallCount.." "..(c.firstOre or "")
  out[#out+1]="回更多功能的保箱清場頁確認。永久清除，不掉物。"
  if c.unknown+c.noSpace>0 then out[#out+1]="野獸無落點"..c.noSpace.." 讀取異常"..c.unknown end
 end
 return table.concat(out,"\n")
end
-- Once an operation is issued only read back its result. Never send it a second time.
local function same32(c,r)
 local k=r.h.k
 local a=at(c,k,c.T.Plant)
 if not a or not a.IsValid or num(a.ID)~=r.id or a.def.Name~=r.name or num(a.Key)~=k then return nil,"目標已變" end
 if a.IsPlayerThing~=r.owned or a.GlowPlant~=r.glow then return nil,"標記已變" end
 local kind,why=class32(c,r.h,a)
 if kind~=r.kind then return nil,why or "類別已變" end
 return a
end
local function erase32(c,r,a)
 c.stage30=r.kind=="box" and "清箱呼叫" or "清植物呼叫"
 c.wait30={r=r,ticks=0}
 c.mgr:RemoveThing(a,false,false)
end
local function stillListed32(c,k,id)
 local l=c.map.Things:GetThingsAtGrid(k)
 if l then for i=0,num(l.Count)-1 do if num(l[i].ID)==id then return true end end end
 return false
end
local function verify32(c,q)
 local r=q.r
 local k=r.h.k
 local a=at(c,k,c.T.Plant)
 local absent=not a and not stillListed32(c,k,r.id)
 c.stage30=r.kind=="box" and "清箱核對" or "清植物核對"
 if absent then
  if r.kind=="box" then c.deleted32=c.deleted32+1 else c.actual.flora=c.actual.flora+1 end
  c.wait30=nil
  return true
 end
 if q.ticks>=12 then error("removal not verified") end
 q.ticks=q.ticks+1
 c.now=c.stage30.." "..q.ticks.."/12"
 return false
end
local function apply33(c,r)
 -- Only a read-only precheck can be skipped. Never retry a removal after issuing it.
 local ok,a,why=pcall(same32,c,r)
 if not ok then return false,"資料未核實" end
 if not a then return false,why end
 erase32(c,r,a)
 return verify32(c,c.wait30)
end
local function verify30(c)
 local q=c.wait30
 if c.fast32 then return verify32(c,q) end
 local r=q.r
 local old=at(c,r.h.k,c.T.Plant)
 c.stage30="清除核對"
 local done=not old
 if done then
  c.actual[r.kind]=c.actual[r.kind]+1
  c.wait30=nil
  return true
 end
 if q.ticks>=12 then error("target update timeout") end
 q.ticks=q.ticks+1
 c.now="等候格子更新 "..q.ticks.."/12"
 return false
end
local function apply29(c,r)
 local h=r.h
 local k=h.k
 local a=at(c,k,c.T.Plant)
 if not a or num(a.ID)~=r.id or a.def.Name~=r.name then return false,"目標已變" end
 if at(c,k,c.T.Npc) or locked(a) then return false,"佔位" end
 if at(c,k,c.T.Item) then return false,"同格物資" end
 local kind,why=class29(c,h,a)
 if not kind or kind~=r.kind then return false,why or "種類改變" end
 local l=c.map.Things:GetThingsAtGrid(k)
 if not l or num(l.Count)~=1 or num(l[0].ID)~=r.id then return false,"混用格" end
 assert(not box31(a.def.Name) and (kind=="ore" or kind=="rock" or kind=="flora"))
 c.stage30="清除呼叫"
 c.wait30={r=r,ticks=0}
 c.mgr:RemoveThing(a,false,false)
 if not verify30(c) then return nil,"核對中" end
 return true
end

local function scan27(c)
 layouts(c)
 danger(c)
 local cells={}
 for _,j in ipairs(c.fixed) do
  for _,h in ipairs(j.cells) do
   if not c.zone[h.k] then
    c.zone[h.k]=h
    cells[#cells+1]=h
   end
  end
 end
 -- Only fixed rooms and outer works are targets. Also exclude reserved plots from landing sites.
 for k in pairs(c.res) do
  local p=c.g:Key2P(k)
  local x,y=num(p[0]),num(p[1])
  for u=math.max(1,x-2),math.min(c.n-2,x+2) do
   for v=math.max(1,y-2),math.min(c.n-2,y+2) do c.buffer[u*c.n+v]=true end
  end
  c.bufn=c.bufn+1
  if c.bufn%80==0 then coroutine.yield() end
 end
 if c.deep29 then return scan29(c,cells) end
 local seen={}
 for i,h in ipairs(cells) do
  if i%32==0 then c.now="查施工格 "..i.."/"..#cells coroutine.yield() end
  local k=h.k
  local a=at(c,k,c.T.Npc)
  local p=at(c,k,c.T.Plant)
  if p and c.hallGrid[k] and p.def.Name=="RockJade" then c.jadeSeen=c.jadeSeen+1 end
  if a or p then
   local ok,open=pcall(safe27,c,h)
   if not ok then c.unknown=c.unknown+1 end
   if ok and open then
    local canRemove=not a
    if a then
     local good,isWild=pcall(valid27,c,h,a,true)
     if not good then c.unknown=c.unknown+1 end
     if good and isWild and not seen[num(a.ID)] then
      local id=num(a.ID)
      local d=spot27(c,h)
      if d then
       c.animals[#c.animals+1]={id=id,h=h,ref=a,to=d,name=a.Race.Name}
       seen[id]=true canRemove=true
      else c.noSpace=c.noSpace+1 end
     end
    end
    if p and canRemove and not seen[num(p.ID)] then
     local good,eligible=pcall(valid27,c,h,p,false)
     if not good then c.unknown=c.unknown+1 end
     if good and eligible then
      local name=p.def.Name
      if name=="RockJade" then
       c.jade=c.jade+1
       c.firstJade=c.firstJade or (" ("..h.x..","..h.y..")")
      end
      c.flora[#c.flora+1]={id=num(p.ID),h=h,name=name}
      seen[num(p.ID)]=true
      c.species[name]=(c.species[name] or 0)+1
     end
    end
   end
  end
 end
end
local function report27(c)
 local s=c.species
 local out={"施工區清場 · 48院及8組",c.now}
 if c.scanned then
  out[#out+1]="預計移走野獸"..#c.animals.." 清植物"..(#c.flora-c.jade)
  out[#out+1]="正殿玉岩可清"..c.jade.."/"..c.jadeSeen..(c.firstJade or "")
  out[#out+1]="含巨銀杏"..(s.TreeGinkgo_Big or 0).." 銀杏"..(s.TreeGinkgo or 0).." 巨松"..(s.TreePine_Big or 0)
  out[#out+1]="龍涎果叢"..(s.Raspberry or 0).." 梨樹"..(s.TreePear or 0).." 藥草"..(s.Healroot or 0)
  if c.noSpace+c.unknown>0 then out[#out+1]="無落點"..c.noSpace.." 讀取異常"..c.unknown end
  if c.build then
   out[#out+1]="已移走"..c.moved.." 清植物"..c.cut.." 清玉岩"..c.jadeCut.." 略過"..c.skipped
  elseif c.complete then
   out[#out+1]="確認會永久清植物和正殿玉岩，不掉物。"
  end
 end
 return table.concat(out,"\n")
end
local function apply27(c,r,animal)
 local h=r.h
 if animal then
  -- Animals can wander while the preview is open. Only move the previewed individual
  -- if its current cell is still inside the same fixed footprint.
  if not r.ref.IsValid then return false end
  h=c.zone[num(r.ref.Key)]
  if not h then return false end
  local a=at(c,h.k,c.T.Npc)
  if not a or num(a.ID)~=r.id or not valid27(c,h,a,true) or a.Race.Name~=r.name or not safe27(c,h) then return false end
  local d=r.to
  if c.buffer[d.x*c.n+d.y] or not free(c,d.k,d.x,d.y,"animal") or not freeArea27(d.k) then return false end
  a:SetPostion(d.k,false,true,false,true)
  local there=assert(at(c,d.k,c.T.Npc))
  assert(a.IsValid and num(a.Key)==d.k and num(there.ID)==r.id)
  c.moved=c.moved+1
 else
  local a=at(c,h.k,c.T.Plant)
  if not a or num(a.ID)~=r.id or a.def.Name~=r.name or not valid27(c,h,a,false) or not safe27(c,h) then return false end
  if at(c,h.k,c.T.Npc) then return false end
  local l=c.map.Things:GetThingsAtGrid(h.k)
  if not l or num(l.Count)~=1 or num(l[0].ID)~=r.id then return false end
  c.mgr:RemoveThing(a,false,false)
  assert(not at(c,h.k,c.T.Plant))
  if r.name=="RockJade" then c.jadeCut=c.jadeCut+1 else c.cut=c.cut+1 end
 end
 return true
end

local function verifyWonders40(c)
 if not c.transplant or c.checked40 then return end
 c.checked40=true
 local n=0
 for _,name in ipairs({"LingShu","Building_DiMu","Building_OuterWorld"}) do
  local ok,p=pcall(function()
   local all=c.map.Things:FindBuildingForName(name)
   if not all or num(all.Count)~=1 then return end
   local b=all[0]
   if not b or not b.IsValid or not b.ID or not c.q39.ids[b.ID] then return end
   local k=num(b.Key)
   local live=at(c,k,c.T.Building)
   if not live or not live.IsValid or live.ID~=b.ID or live.def.Name~=name or num(live.Key)~=k or
    live.BuildingState~=X.g_emBuildingState.Working then return end
   return point37(c,k)
  end)
  if ok and p then n=n+1 c.results37[name]=p
  else c.results37[name]="未核" end
 end
 c.checked40=n
end
local function summary(c)
 if c.deep29 then return report29(c) end
 if c.wild27 then return report27(c) end
 local out={c.seed.." · "..c.n.."格",c.now}
 if c.build and c.scanned and not c.clear and not c.failure37 then
  local q=c.q39
  local s=c.pave38
  local y=c.yard38
  local a,b=c.built37,c.prior40
  out[#out+1]="合計 "..(a.rooms+b.rooms).."院 "..(a.outer+b.outer).."組 "..(c.checked40 or (a.wonders+b.wonders)).."奇觀"
  out[#out+1]="新建"..c.pieces.."件 新院"..a.rooms.." 重試成功"..c.saved40..(c.unread38 and " 材料待核" or "")
  if q.index<=#q.rows then out[#out+1]="待驗收 "..(#q.rows-q.index+1).."件" else out[#out+1]="驗收"..(q.index-1).."/"..#q.rows.." 待料"..q.waiting.." 提示"..q.text.." 未核"..q.unknown end
  if not c.patch40 then out[#out+1]="解除建造單"..q.removed.." 釋放餘額"..c.refund38 end
  if q.special then out[#out+1]="未核 "..q.special end
  if s and not s.enabled then out[#out+1]="鋪地接口不可用" end
  if q.sample or q.issue then out[#out+1]="待查 "..(q.sample or q.issue) end
  if c.diff38 then out[#out+1]=c.diff38 end
  local t=c.roof40
  out[#out+1]="頂回讀"..q.roof.."/"..#t.rows.." 補"..t.added.." 改"..(t.changed41 or 0).." 留"..t.kept.." 未核"..q.roofFail
  if t.sample41 then out[#out+1]="留牆"..(t["牆"] or 0).." 門"..(t["門"] or 0).." 例"..t.sample41 end
  if c.room41 then out[#out+1]="院44 "..c.room41 end
  if c.block41 then out[#out+1]="曾阻"..c.block41 end
  if t.first then out[#out+1]="查頂 "..t.first end
  if s and not c.patch40 then out[#out+1]="鋪地"..s.tiles.." 路"..s.road end
  if y then out[#out+1]="清草木"..y.removed.." 糞便"..y.cleaned.." 填水"..c.filled35.." 移獸"..c.moved35 end
  local r=c.results37
  if r.LingShu then out[#out+1]="樹"..r.LingShu.." 碑"..(r.Building_DiMu or "待查").." 裂"..(r.Building_OuterWorld or "待查") end
  local skipped={}
  for k,v in pairs(c.reasons) do skipped[#skipped+1]=k..v end
  table.sort(skipped)
  local gaps={}
  for _,v in pairs(c.gaps40) do gaps[#gaps+1]=v end
  table.sort(gaps)
  if #gaps>0 then
   for i=1,math.min(2,#gaps) do out[#out+1]=gaps[i] end
  elseif #skipped>0 then out[#out+1]="略過 "..table.concat(skipped," ") end
  return table.concat(out,"\n")
 end
 if c.failure37 then
  return table.concat({c.now,c.failure37,"已核實 "..c.done.."區 "..c.pieces.."件",
   "移植"..c.used.tree.." 搬物"..c.used.item.." 移獸"..c.moved35.." 填水"..c.filled35},"\n")
 end
 if c.scanned then
  out[#out+1]=(c.clear and "預檢可清 " or "預檢可建 ")..c.by.rooms.."院 "..c.by.wonders.."奇觀 "..c.by.outer.."組，已有"..c.had.." 待查"..c.wait
  if c.transplant then
   local s=c.pave38
   local y=c.yard38
   if c.build then
    out[#out+1]="清草木"..y.removed.." 略"..y.skipped.." 鋪地"..s.tiles.." 石路"..s.road.." 接門"..s.linked
    out[#out+1]="釋放新增需求"..c.refund38..(c.unread38 and " 部分未核" or " 核對"..c.clean38)
    if c.diff38 then out[#out+1]=c.diff38 end
   else
    out[#out+1]="宮內清草木"..(#y.list-y.waste).." 糞便"..y.waste.." 搬物"..c.est.item.." 清岩"..c.est.rock.." 略花瓶"..c.omit31
   end
   if not s.enabled then out[#out+1]="鋪地接口不可用" end
  else
   out[#out+1]="預計清草木"..c.est.grass.." 移樹"..c.est.tree.." 搬物"..c.est.item..(c.rock and " 清岩"..c.est.rock or "")
  end
  if c.transplant then
   if c.build then
    out[#out+1]="已填水"..c.filled35.." 移獸"..c.moved35.." 靈土清石"..c.preserved35
   else
    out[#out+1]="預計填水"..c.wet35.."格"..(c.first35 or "").." 移獸"..c.wild35.."（敵獸"..c.hostiles36.."）"
    if not c.set35 then out[#out+1]="填水功能不可用，保留水域。" end
   end
  end
  if c.transplant and not c.build then
   local a=c.prior40
   out[#out+1]="已辨識 "..a.rooms.."院 "..a.outer.."組 "..a.wonders.."奇觀"
   if c.room41 then out[#out+1]="院44 "..c.room41
   else out[#out+1]="院44 "..(c.block41 or "待建").." 備選"..(c.first41 or "無") end
   out[#out+1]="舊頂差異"..c.different41.." 牆"..(c.different41-(c.door41 or 0)).." 門"..(c.door41 or 0)..(c.snapError41 and " 部分未讀" or "")
   local nc,nw=0,0
   for _,set in pairs(c.altCut37) do for _ in pairs(set) do nc=nc+1 end end
   for _,set in pairs(c.altWater37) do for _ in pairs(set) do nw=nw+1 end end
   if nc+nw>0 then out[#out+1]="奇觀含備選最多清草木岩"..nc.." 填水"..nw end
  end
  if c.hall and not c.build and not c.transplant then out[#out+1]="正殿預檢 "..c.hall end
  if c.build and not c.clear then
   out[#out+1]="本次建成 "..c.built37.rooms.."院 "..c.built37.outer.."組 "..c.built37.wonders.."奇觀"
  end
  if c.results37.LingShu then
   local r=c.results37
   out[#out+1]="樹"..(r.LingShu or "待查").." 碑"..(r.Building_DiMu or "待查").." 裂"..(r.Building_OuterWorld or "待查")
  end
  if #c.coords>0 and not c.build then out[#out+1]="改址"..c.shift.." "..table.concat(c.coords," ") end
 end
 if c.build then
  if c.transplant then out[#out+1]="核實"..c.pieces.."件 搬物"..c.used.item.." 清岩"..c.used.rock.." 保留地格"..c.pave38.reserved
  else out[#out+1]="完成"..c.done.."區 "..(c.clear and "未建造" or (c.pieces.."件")).."，清草木"..c.used.grass..(c.rock and " 清岩"..c.used.rock or "")..(c.clear and "" or (c.transplant and " 移植" or " 移樹")..c.used.tree.." 搬物"..c.used.item) end
 end
 local reasons={}
 for k,v in pairs(c.reasons) do reasons[#reasons+1]=k..v end
 table.sort(reasons)
 if #reasons>0 then out[#out+1]="略過首因 "..table.concat(reasons," ") end
 if #c.skips37>0 then out[#out+1]="略過 "..table.concat(c.skips37," ") end
 for _,v in ipairs(c.notes36) do out[#out+1]=v end
 if c.scanned and not c.build and #c.notes36==0 then
  local rank={}
  for _,e in pairs(c.examples) do rank[#rank+1]=e end
  table.sort(rank,function(a,b)
   if a.hits~=b.hits then return a.hits>b.hits end
   return a.where<b.where
  end)
  if #rank>0 then
   local hits={}
   for i=1,math.min(2,#rank) do hits[i]=rank[i].where.."×"..rank[i].hits.." "..rank[i].reason end
   out[#out+1]="受阻例 "..table.concat(hits," ")
  end
 end
 return table.concat(out,"\n")
end
local function finish(msg)
 local c=M.active
 c.now=msg
 M.last=summary(c)
 M.active=nil
 return M.last
end
-- Separate player-confirmed native job. Never remove or replace an ore object.
local function hallJade(confirm)
 local prior=M.jade26
 M.jade26=nil
 local map=X.World.Instance.map
 local g=X.GridMgr.Inst
 local n=num(g.Size)
 if not home(map) or n<123 or num(g.GridCount)~=n*n then return "地圖或無極未確認，未下令。" end
 if not map.NoFog then return "請先選仙宮營造①預覽清場揭霧，再查正殿。" end
 if confirm and (not prior or prior.map~=map or prior.n~=n) then return "請先選①查正殿玉岩，未下令。" end
 local c={T=X.g_emThingType,map=map,g=g,n=n,o=math.floor((n-121)/2)-1,scope="hall",fixed={},res={}}
 layouts(c)
 local j=assert(c.fixed[1])
 assert(j.hall and #c.fixed==1)
 danger(c)
 if unsafe(c,j) then return "正殿附近有敵對或首領，未下令。" end
 local total,ready,queued,first=0,0,0,nil
 for _,h in ipairs(j.cells) do
  local k=h.k
  if at(c,k,c.T.Building) or virtual(c,k) then return "正殿範圍已有建築或藍圖，未下令。" end
  local a=at(c,k,c.T.Plant)
  if a and a.def.Name=="RockJade" then
   total=total+1
   local t=map.Terrain:GetTerrain(k)
   local l=map.Things:GetThingsAtGrid(k)
   if a:CheckCommandSingle("Mine") then queued=queued+1
   elseif a.IsValid and not locked(a) and a.ThingType==c.T.Plant and matches(a,"Mine")
    and a.IsPlayerThing==false and num(a.Count)==1 and not a.AtRoom and not a.bLingPlant
    and not a.InYunYang and not a.areaLingPlant and not a.GlowPlant and num(a.Key)==k
    and t and t.IsWater==false and ground[t.Name] and num(t.IsFloor)==0 and not h.pool
    and not gardenBlock(k) and not at(c,k,c.T.Npc) and not at(c,k,c.T.Item)
    and l and num(l.Count)==1 and num(l[0].ID)==num(a.ID) then
    local safe=true
    for x=h.x-1,h.x+1 do for y=h.y-1,h.y+1 do
     local p=key(c,x,y)
     if not p or virtual(c,p) or at(c,p,c.T.Building) then safe=false end
    end end
    if safe then
     ready=ready+1
     if not first then first={map=map,n=n,k=k,id=num(a.ID),xy="("..h.x..","..h.y..")"} end
    end
   end
  end
 end
 if not confirm then
  M.jade26=first
  return "正殿玉岩"..total.." 已標記"..queued.." 可標記"..ready.."\n"..(first and "②只標記玉岩"..first.xy.."，交由弟子採礦。" or "沒有可新增的採礦指令。").."\n本次只查詢，未下令。"
 end
 if not first or first.k~=prior.k or first.id~=prior.id then return "目標有變，未下令。請重查。" end
 local a=at(c,first.k,c.T.Plant)
 if not a or num(a.ID)~=first.id or a.def.Name~="RockJade" or a:CheckCommandSingle("Mine") then return "目標有變，請重查。" end
 local ok,marked=pcall(function()
  a:AddCommandIfNotExist("Mine")
  return a:CheckCommandSingle("Mine")
 end)
 if ok and marked then return "玉岩"..first.xy.." 已標記採礦，尚未採完。待弟子採完再預覽全宮。" end
 return "採礦指令未核實，請查看玉岩"..first.xy.." 的標記，勿連按。"
end
local function start(mode,scope,patch40,align41)
 M.jade26=nil M.work41=nil
 M.pending27=nil M.details29=nil
 local rock=mode=="survey23" or mode=="clear23" or mode=="build23"
 local clear=mode=="grass23" or mode=="clear23" or (mode=="survey23" and scope~="all")
 if rock then
  assert((scope=="all" and not clear) or ((scope=="grounds" or scope=="hall") and clear))
 end
 local map=X.World.Instance.map
 local g=X.GridMgr.Inst
 local n=num(g.Size)
 if n<123 or n*n~=num(g.GridCount) then return "需要至少123格的正方形地圖。" end
 if not home(map) then return "未確認無極在場，未啟動。" end
 local ok,s=pcall(function() return map.Seed end)
 local seed=ok and type(s)=="string" and s~="" and #s<=96 and not s:find("[<>%c]") and s or "種子未讀到"
 if seed==candidate then seed=seed.."（建議種子）" end
 local T=X.g_emThingType
 local c={sw31={},shift31=0,omit31=0,kept31=0,planted31=0,plants={Healroot=0,TreeGinkgo=0,TreePine_Big=0},examples={},transplant=rock and not clear,seed=seed,n=n,map=map,g=g,T=T,o=math.floor((n-121)/2)-1,types={T.Item,T.Plant,T.Npc,T.Building},movable={T.Item,T.Plant},
  mgr=X.ThingMgr.Instance,grassOnly=mode=="grass23",build=mode=="grass23" or mode=="build" or mode=="clear23" or mode=="build23",rock=rock,clear=clear,empty=0,scope=scope,strict=false,res={},fixed={},work={},taken={},proposed={},reasons={},
  used={tree=0,item=0,grass=0,rock=0},est={tree=0,item=0,grass=0,rock=0},coords={},by={rooms=0,wonders=0,outer=0},
  ready=0,had=0,done=0,pieces=0,shift=0,wait=0,index=1,now="等待解除暫停"}
 c.alt41={} c.snap41={} c.fresh41={} c.align41=align41 c.different41=0
 c.patch40=patch40 c.cut40={} c.gaps40={} c.backlog40={} c.round40=0 c.saved40=0
 c.roof40={rows={},index=1,pause=12,added=0,kept=0}
 c.prior40={rooms=0,outer=0,wonders=0}
 c.clean38=0 c.refund38=0
 c.q39={rows={},ids={},removed=0,roof=0,roofFail=0,index=1,delay=12,waiting=0,unknown=0,text=0}
 c.built37={rooms=0,outer=0,wonders=0} c.skips37={}
 c.owner37={} c.sites37={} c.results37={}
 c.altWater37={} c.altCut37={}
 for _,title in ipairs({"樹","碑","裂"}) do c.altWater37[title]={} c.altCut37[title]={} end
 c.planned36={} c.approve36={} c.hostiles36=0 c.notes36={}
 c.water35={} c.wet35=0 c.wild35=0 c.moved35=0 c.filled35=0 c.preserved35=0 c.evict35={}
 if c.transplant then
  local ok,set=pcall(function() return c.map.Terrain.SetTerrain end)
  c.set35=ok and (type(set)=="function" or type(set)=="userdata")
  c.yard38={waste=0,cleaned=0,list={},by={},pool={},idx=1,removed=0,skipped=0}
  local can,inspect=pcall(function() return c.map.Terrain.CheckTerrain or c.map.Terrain.GetTerrainDataUnit end)
  c.pave38={doors={},q={},enabled=c.set35 and can and inspect~=nil,tiles=0,road=0,linked=0,reserved=0}
  if c.build and M.survey35 and M.survey35.map==map and M.survey35.n==n then c.permit35=M.survey35.water c.allowed36=M.survey35.enemies
   c.permit38=M.survey35.brush
   c.alt41=M.survey35.alt41 or {} c.snap41=M.survey35.snap41 or {}
   c.sitesPermit37=M.survey35.sites c.waterPermit37=M.survey35.alt c.cutPermit37=M.survey35.cuts
  end
 end
 M.survey35=nil
 if mode=="wild27" then
  if scope=="deep29" or scope=="keepPreview34" then
   c.keepPreview34=scope=="keepPreview34"
   c.deep29=true c.notes={} c.hallCount=0
   c.boxes32={} c.plants32={} c.flags32=0 c.seen32={} c.deleted32=0
   c.planned={ore=0,rock=0,box=0,flora=0} c.actual={ore=0,rock=0,box=0,flora=0}
  end
  if not map.NoFog and not c.deep29 and scope~="reveal" then return "未確認揭霧。請選動植物清場①揭霧並預覽。" end
  if not map.NoFog then c.fogWait=0 c.now="等待解除暫停後揭霧" end
  c.wild27=true c.scope="grounds" c.zone={} c.buffer={} c.dest={} c.bufn=0
  c.hallGrid={} c.jade=0 c.jadeCut=0 c.jadeSeen=0
  c.animals={} c.flora={} c.species={} c.unknown=0 c.noSpace=0
  c.moved=0 c.cut=0 c.skipped=0
  c.co=coroutine.create(function() scan27(c) end)
  M.active=c
  if c.fogWait then return "已排程。解除暫停後揭霧並預覽，不清場。回仙宮營造⑤查結果。" end
  if c.deep29 then return "已排程，預覽不清場。解除暫停後回仙宮營造⑤查結果。" end
  return "已排程，預覽動植物及正殿玉岩。解除暫停後到仙宮營造⑤查清場數量。"
 end
 c.co=coroutine.create(function() scan(c) end)
 M.active=c
 return seed.."\n"..(c.build and (c.grassOnly and "只清施工區野草。" or c.clear and "預檢後只清草及普通岩。" or "已排程，預檢後自動施工。") or "已排程，只查詢不施工。").."關閉視窗並解除暫停，再到仙宮營造⑤查結果。"
end
-- Match a complete enclosure before considering individual neutral fixtures.
-- All pending selections are transient. Re-read the live object at commit time.
do
local function locate(c,j,dx,dy)
 local rows={}
 for _,a in ipairs(j.parts) do
  local k=a[1]
  if dx~=0 or dy~=0 then
   local p=c.g:Key2P(k)
   k=key(c,num(p[0])+dx,num(p[1])+dy)
  end
  local b=k and at(c,k,c.T.Building)
  if b and b.IsValid and b.Key==k and b.def.Name==a[2] and b.ID and b.ID>0 and
   b.BuildingState==X.g_emBuildingState.Working and not virtual(c,k) then
   rows[#rows+1]={k=k,id=b.ID,name=a[2],stuff=a[3]}
  elseif j.group=="outer" or a[2]=="Wall" or a[2]=="Door" then return end
 end
 return rows
end
local function match(c,j)
 local rows=locate(c,j,0,0)
 if rows or j.group~="rooms" then return rows end
 for _,d in ipairs(offsets32) do
  rows=locate(c,j,d[1],d[2])
  if rows then return rows end
 end
end
local function eligible(c,r)
 local b=at(c,r.k,c.T.Building)
 if not b or not b.IsValid or b.ID~=r.id or b.Key~=r.k or b.def.Name~=r.name or
  b.BuildingState~=X.g_emBuildingState.Working or virtual(c,r.k) then return "skip" end
 if b.IsPlayerThing then return "owned" end
 local camp=X.Fight.g_emFightCamp
 if camp.None==nil or camp.Player==nil or b.Camp~=camp.None or b.IsPlayerThing~=false or
  b.IsEnemyThing or locked(b) or not b.SetCamp then return "skip" end
 local stuff=b.StuffDef
 if (stuff and stuff.Name or nil)~=r.stuff then return "skip" end
 if b.CheckCommandSingle and b:CheckCommandSingle("Build",false) then return "build" end
 local pm=b.ProduceMachine
 if pm and (not pm.m_lisProduceList or num(pm.m_lisProduceList.Count)~=0) then return "busy" end
 return "pending",b
end
local function preview42(map)
 local g=X.GridMgr.Inst
 local n=num(g.Size)
 if n<123 or n*n~=num(g.GridCount) then return "地圖大小不支援。" end
 local c={map=map,g=g,n=n,o=math.floor((n-121)/2)-1,scope="all",T=X.g_emThingType,fixed={},res={},
  rows={},index=1,done=0,skip=0,unknown=0,work=0,ready=0}
 layouts(c)
 local seen,stats={},{owned=0,skip=0,unread=0,build=0,busy=0,pending=0}
 local rooms,outer,work=0,0,0
 for _,j in ipairs(c.fixed) do
  local rows=match(c,j)
  if rows then
   if j.group=="rooms" then rooms=rooms+1 else outer=outer+1 end
   for _,r in ipairs(rows) do
    if not seen[r.id] then
     seen[r.id]=true
     local ok,state=pcall(eligible,c,r)
     if not ok then state="unread" end
     stats[state]=stats[state]+1
     if state=="pending" then
      c.rows[#c.rows+1]=r
      if workshopType41(r.name) then work=work+1 end
     end
    end
   end
  end
 end
 c.fixed=nil c.res=nil
 if #c.rows>0 then M.plan42=c end
 return table.concat({"識別 "..rooms.."院 "..outer.."組，已屬本門 "..stats.owned,
  "可修中立 "..#c.rows.."，含工坊 "..work,
  "建造單 "..stats.build.." 忙碌 "..stats.busy.." 略過 "..stats.skip.." 未讀 "..stats.unread,
  #c.rows>0 and "尚未修改。確認後只改符合條件的建築歸屬。" or "沒有可改歸屬的建築，請查工坊及解鎖狀態。"},"\n")
end
local function result(c)
 return "已檢 "..(c.index-1).."/"..#c.rows.." 歸屬已核 "..c.done.."\n略過 "..c.skip.." 未核 "..c.unknown..
  "\n已改工坊中可讀配方 "..c.ready.."/"..c.work.."。請重新點選建築。"
end
local function apply(c,r)
 local state,b=eligible(c,r)
 if state~="pending" then return "skip" end
 b:SetCamp(X.Fight.g_emFightCamp.Player)
 b=at(c,r.k,c.T.Building)
 if not b or not b.IsValid or b.ID~=r.id or b.Key~=r.k or b.def.Name~=r.name or
  b.Camp~=X.Fight.g_emFightCamp.Player or b.IsPlayerThing~=true then return "unknown" end
 if workshopType41(r.name) then
  c.work=c.work+1
  local x=get41(c,r)
  if x and x.n>0 then c.ready=c.ready+1 end
 end
 return "done"
end
local function sameMap(c)
 return c.map==X.World.Instance.map and c.n==num(X.GridMgr.Inst.Size) and home(c.map)
end
function M:RepairStep42()
 local c=self.repair42
 assert(sameMap(c))
 for i=c.index,math.min(#c.rows,c.index+47) do
  local ok,state=pcall(apply,c,c.rows[i])
  if not ok then state="unknown" end
  c[state]=c[state]+1 c.index=i+1
  if state=="unknown" then
   self.last="歸屬未核，停止。請重讀副本。\n"..result(c)
   self.repair42=nil
   return
  end
 end
 if c.index>#c.rows then self.last="修復結束。\n"..result(c) self.repair42=nil end
end
local function list42()
 local ids,seen,levels={}, {},{}
 local function add(id)
  if type(id)=="string" and id~="" and not seen[id] then seen[id]=true ids[#ids+1]=id end
 end
 for id in string.gmatch("BambooBed BambooLight Barrier Barrier2 BasePracticePlace Bed Bonfire Build_BaiManFang Build_KunLunFang Build_TheBigGate Build_WanYaoMen Building_BaBaoGongDe_Our Building_BambooPavilion Building_BambooScreen1 Building_BambooScreen2 Building_BigCenser Building_BigSwordPillar Building_BigTomb Building_BigTripod Building_BigVase Building_BingFengDiaoSu Building_BookShelf Building_BookShelf_CangJing Building_ChaShu1 Building_ChaShu2 Building_ChangMingDeng Building_CongRong1 Building_CongRong2 Building_DiMuJiDeng Building_DiMuJiQi Building_DiMuKuiShou Building_DiMuMiXue Building_Flag1 Building_Flag2 Building_Flag3 Building_Gu Building_GuMu1 Building_GuMu2 Building_GuMu3 Building_GuMu4 Building_GuMu5 Building_GuMu6 Building_HuangLongDengTai Building_HuoDing Building_ItemShelf Building_JiaShan1 Building_JiaShan2 Building_JianYiFuDiao Building_JuXingShouGu Building_JuXingXiangLu Building_KuLouDeng Building_KuLouHuaPing Building_LianFaTan Building_LianHuaDengTai Building_LingDiShuiChi Building_LingShu1 Building_LingShu2 Building_LingShu3 Building_LingShu4 Building_LingShu5 Building_LingShu6 Building_LingYuFeng_Our Building_LongXingYuanPan Building_LuoTuoCao Building_MagicCushion Building_MoMenJiQi Building_MoMenJiQi1 Building_MoWenHuaPing Building_MoZhuaDiaoSu Building_PenZai1 Building_PenZai2 Building_QiQingQingTongShu_Our Building_QiShaJianZhu Building_QiShaShenBei_Our Building_QiShi1 Building_QiShi2 Building_QiShi3 Building_QiShi4 Building_QiShi5 Building_QiShi6 Building_QingShaDeng Building_QingTongFanQi Building_QingTongLong Building_QingTongShouXiangLu Building_SacrificialTable Building_Screen1 Building_ShaShenMu1 Building_ShaShenMu2 Building_ShaShenMu3 Building_ShaShenMu4 Building_ShaZhang1 Building_ShaZhang2 Building_ShangGuCanJi1 Building_ShangGuCanJi2 Building_ShangGuCanJi3 Building_ShangGuCanJi4 Building_ShangGuCanJi5 Building_ShangGuShouHai1 Building_ShangGuShouHai2 Building_ShangGuShouHai3 Building_ShangGuShouHai4 Building_ShiBei Building_ShiCheJu1 Building_ShiCheJu2 Building_ShiCheJu3 Building_ShuShanJianChi_Our Building_ShuZhuangTai Building_ShuiLianTai Building_ShuiShenHuaShu1 Building_ShuiShenHuaShu2 Building_ShuiShenHuaShu3 Building_ShuiZhongQiShi1 Building_ShuiZhongQiShi2 Building_ShuiZhongQiShi3 Building_ShuiZhongQiShi4 Building_ShuiZhongQiShi5 Building_ShuiZhongQiShi6 Building_SleeveSpace Building_SleeveSpace1 Building_SmallCenser Building_SmallTripod Building_SmallVase Building_Spring2021_1 Building_Spring2021_10 Building_Spring2021_2 Building_Spring2021_3 Building_Spring2021_4 Building_Spring2021_5 Building_Spring2021_6 Building_Spring2021_7 Building_Spring2021_8 Building_Spring2021_9 Building_Statue1 Building_Statue2 Building_Statue3 Building_StoneLion Building_StoneLion2 Building_StoneLion3 Building_StoneMan Building_TaiXuanBingZhu Building_TaoShu1 Building_TaoShu2 Building_TaoShu3 Building_TengLongZhu Building_TianSheQi Building_Tomb Building_Tower Building_Tower2 Building_WanDaoZunFaZuo_Our Building_WanGuXieFaTan_Our Building_WaterWheel Building_WuDangSong1 Building_WuDangSong2 Building_WuDangSong3 Building_WuDangSong4 Building_WuLongXuanJinTa_Our Building_XiaoDanLu1 Building_XiaoDanLu2 Building_XieLongDiaoXiang Building_XiePingFeng Building_XieXiDeng Building_XiongKuiDeng Building_XuanCiTianKeng_Our Building_XuanYinShengQuan_Our Building_YanDiTai Building_YaoHuoPen Building_YaoShouDing Building_YaoZuDiaoXiang Building_YaoZuXingJia Building_YaoZuYiHai_Our Building_YuHeQingLian1 Building_YuHeQingLian2 Building_YuHeQingLian3 Building_YuShu1 Building_YuShu2 Building_YuShu3 Building_YuShu4 Building_YuShu5 Building_YuShu6 Building_Zhong Building_ZhouTianXingDouPan_Our Building_ZiXiaoJuShu CageShelf CalligraphyTable Candlestick Carpet1 Cushion DanStove Door Door_WanYao DoubleBed ExploreBackPlace FengShui FillFertileSoil FillShallowWater FillSoil Firecracker Floor1 Floor10 Floor11 Floor12 Floor13 Floor14 Floor15 Floor16 Floor17 Floor18 Floor19 Floor2 Floor20 Floor21 Floor22 Floor23 Floor24 Floor25 Floor26 Floor27 Floor28 Floor29 Floor3 Floor30 Floor31 Floor32 Floor33 Floor4 Floor5 Floor6 Floor7 Floor8 Floor9 Furnace GoTable GuzhengTable HandWorkTable IncenseTripod Kitchen LSEnemyBodyCarryPlace LSEnemyCarryPlace LSMortalBodyCarryPlace LSMortalCarryPlace LSNeiBodyCarryPlace LSVistorBodyCarryPlace LSVistorCarryPlace LSWaiBodyCarryPlace Lantern Lantern1 Lantern3 Lantern4 Lantern5 Lantern6 Lantern_S1 LingShouShitPlace LsDogHouse LsDog_Carve LsDragon_Carve LsFox_Carve LsPanda_Carve LsPhoenix_Carve LsXuanWu_Carve MaterialWorkPlace MedicineTable MillStone PuppetPlace RedWallDownLeft RedWallDownLeftS RedWallDownLeftTiny RedWallDownLeftTinyS RedWallDrum RedWallGate RedWallHorizontal RedWallHorizontalS RedWallMidRight RedWallMidRightS RedWallMidUp RedWallMidUpS RedWallUpLeft RedWallUpLeftS RedWallUpLeftTiny RedWallUpLeftTinyS RedWallVertical RedWallVerticalHalf RedWallVerticalHalfS RedWallVerticalS RefiningCushion SmallPool SmallTable StoneMaker StoneRoof StoneRoof_SpringFestival StreetLight StreetLight1 StreetLight2 Table TailorTable TextileTable TheGate TicTacToe TrainingDummy TurTleMonu Wall WaterTank WeaponMaker Well WoodRoof WoodRoof_SpringFestival WoodShed WorkPlace WuDangBigGate WuDangDivine WuDangFlag WuDangPuTuan WuDangScreen WuDangXianHeDeng WuDangXiangLu WuDangXuanWuDeng YaoRoof ZhenWuCarve","%S+") do add(id) end
 local native=pcall(function()
  local found,groups=X.UILogicMgr.Instance.MainMenuListDatas:TryGetValue("Builds")
  assert(found and groups)
  local it=groups:GetEnumerator()
  while it:MoveNext() do
   local entries=it.Current.Value
   for i=0,num(entries.Count)-1 do
    local item=entries[i]
    if item and item.CMDType=="Build" and type(item.ObjName)=="string" and item.ObjName~="" then
     local id=item.ObjName
     add(id)
     local lv=num(item.Unlock)
     levels[id]=math.min(levels[id] or lv,lv)
    end
   end
  end
  assert(next(levels))
 end)
 return ids,levels,native
end
local function unlock42(commit)
 local school=X.SchoolMgr.Instance
 local ids,levels,native=list42()
 local status={auto=0,have=0,new=0,missing=0,unknown=0,locked=0}
 local gated,top=0,0
 local function check(id)
  local def=X.ThingMgr.Instance:GetDef(X.g_emThingType.Building,id,false)
  if not def or not def.Building or (def.Disable and num(def.Disable)>0) then return "missing" end
  local level=levels[id]
  if level then
   if level>num(school.UnLockLevel) then gated=gated+1 end
   top=math.max(top,level)
  end
  if num(def.Building.AutoUnLock or 0)>0 then return "auto" end
  local function read() return school:IsBuildingInUnLockList(id) end
  local ok,was=pcall(read)
  if ok and was==true then return "have" end
  if not commit then return ok and was==false and "locked" or "unknown" end
  school:UnLockBuilding(id)
  local yes,now=pcall(read)
  if yes and now==true then return ok and was==false and "new" or "have" end
  return yes and now==false and "locked" or "unknown"
 end
 for _,id in ipairs(ids) do
  local ok,v=pcall(check,id)
  if not ok then v="unknown" end
  status[v]=status[v]+1
 end
 return table.concat({(commit and "已處理解鎖 " or "只讀檢查 ")..#ids.." 項",
  "自動 "..status.auto.." 已列名 "..status.have.." 新增 "..status.new,
  "仍鎖 "..status.locked.." 缺失或停用 "..status.missing.." 未核 "..status.unknown,
  native and ("另受等級限制 "..gated.."（門派 "..num(school.UnLockLevel).."，最高需求 "..top.."）") or "未完整讀到建造選單，等級待核。",
  "只核對建築。另有配方、劇情和材料條件。"},"\n")
end
-- Separate opt-in. Do not change renown, story flags, or forge recipe lists.
local function raise42()
 local ids,levels,native=list42()
 if not native then return "未完整讀到建造選單，未加分。" end
 local target=0
 for _,id in ipairs(ids) do
  if levels[id] then
   local def=X.ThingMgr.Instance:GetDef(X.g_emThingType.Building,id,false)
   if def and def.Building and num(def.Disable or 0)==0 then target=math.max(target,levels[id]) end
  end
 end
 local school=X.SchoolMgr.Instance
 local before=num(school.UnLockLevel)
 if before>=target then return "建造等級已足夠，未加分。" end
 local initial=num(school.UnLockScore)
 local now=initial
 local level=before
 for i=1,500 do
  local ok,n,l=pcall(function()
   school:AddUnLockScore(10)
   return num(school.UnLockScore),num(school.UnLockLevel)
  end)
  if not ok or n~=now+10 or l<level then return "積分變化未核，已停。請重讀測試副本。" end
  now=n level=l
  if level>=target then break end
 end
 return "門派解鎖積分 +"..(now-initial).."，等級 "..before.." → "..level.."，建造需求 "..target..
  (level>=target and "。請重開建造欄核對。" or "。已到單次上限，等級仍不足。")
end
function M:Service42(op)
 if self.remodel65 then return "逐格改建中。" end
 if op=="status" then return self.repair42 and result(self.repair42) or self.last or "尚未修復。" end
 if self.active or self.repair42 then return "請先等本次工程結束。" end
 local map=X.World.Instance.map
 local plan=self.plan42
 self.plan42=nil
 if not home(map) then return "未確認無極在場。" end
 self.work41=nil
 if op=="scan" then return preview42(map) end
 if op=="confirm" then
  if not plan or not sameMap(plan) then return "請先在本圖重新檢查歸屬。" end
  self.survey35=nil self.pending27=nil self.repair42=plan
  return "開始核對 "..#plan.rows.." 件。關窗解除暫停，⑤查結果。"
 end
 if op=="level" then return raise42() end
 if op=="inspect" or op=="unlock" then return unlock42(op=="unlock") end
 return "未執行。"
end
end
function M:Smart22(op,scope)
 if self.remodel65 and op~="status" then return "逐格改建中，請先到全自動託管查看或停止。" end
 if self.repair42 then
  if op=="status" then return self:Service42("status") end
  if op=="stop" then
   self.last="已停止，已修改的歸屬保留。\n"..self:Service42("status")
   self.repair42=nil
   return self.last
  end
  return "正在修復歸屬，請等候。"
 end
 if op~="status" then self.plan42=nil end
 if op=="status" then return self.active and summary(self.active) or self.last or "尚未驗收。" end
 if op=="stop" then self.survey35=nil self.work41=nil self.jade26=nil end
 if op=="stop" and self.active and (self.active.wait30 or self.active.verify35 or self.active.pending37 or (self.active.yard38 and (self.active.yard38.wait or self.active.pave38.wait))) then
  self.pending27=nil
  return finish("已停，最後一項未核實。勿存檔，重讀備份。")
 end
 if op=="stop" then self.pending27=nil return self.active and finish("已停止，已完成部分保留。") or "沒有進行中的工程。" end
 if self.active then return "正在處理，未重複啟動。\n"..summary(self.active) end
 if op=="wild27" then
  if scope=="details29" then return details29() end
  if scope=="deep29" or scope=="keepPreview34" then return start("wild27",scope) end
  if scope=="reveal" then return start("wild27","reveal") end
  if scope=="inspect" then return start("wild27","grounds") end
  local c=self.pending27
  if scope=="clear29" or scope=="box30" or scope=="direct32" then return "舊操作已停用。請回仙宮營造①預覽清場。" end
  local deep=scope=="keep30" or scope=="direct33"
  if c and (deep~=(c.deep29==true) or (deep and c.keepPreview34~=(scope=="keep30"))) then return "預覽與確認不符，請在相應選單重新預覽。未清場。" end
  self.pending27=nil
  if (scope~="confirm" and not deep) or not c or not c.complete or c.map~=X.World.Instance.map or c.n~=num(X.GridMgr.Inst.Size)
    or not home(c.map) or not c.map.NoFog then return "本圖未有可用的清場預覽，請先預覽。" end
  if scope=="direct33" then
   c.fast32=true
   c.mode30="施工區永久清植物及貨箱"
   c.animals={}
   c.flora=c.plants32
   for _,a in ipairs(c.boxes32) do c.flora[#c.flora+1]=a end
  elseif deep then
   c.noBoxes30=true
   c.mode30="清場保留貨箱"
  end
  if #c.animals+#c.flora==0 then return "沒有可清目標。" end
  c.build=true c.strict=true c.now="等待解除暫停，只清預覽名單"
  self.active=c
  if c.deep29 then return "已確認"..c.mode30.."。解除暫停後回仙宮營造⑤查結果。未建造。" end
  return "已確認，移走野生動物，清除預覽所列植物及正殿玉岩。解除暫停後到仙宮營造⑤查結果。"
 end
 self.pending27=nil
 if op=="jade26" then
  self.survey35=nil
  if scope~="inspect" and scope~="mark" then return "未確認操作，未下令。" end
  local ok,msg=pcall(hallJade,scope=="mark")
  if not ok then self.jade26=nil return "未能核實正殿玉岩資料，請查看原版採礦標記。" end
  return msg
 end
 assert(op=="grass23" or op=="preview" or op=="build" or op=="survey23" or op=="clear23" or op=="build23")
 if op=="build23" then
  local v=self.survey35
  if not v or v.map~=X.World.Instance.map or v.n~=num(X.GridMgr.Inst.Size) then return "請先完成本圖③預覽，未施工。" end
  if scope=="patch40" or scope=="align41" then return start(op,"all",true,scope=="align41") end
 end
 return start(op,scope)
end
local function step(c)
 if c.deep29 and not c.wait30 then target30(c,nil,"檢查地圖") end
 if (c.wait30 or c.verify35 or c.pending37 or (c.yard38 and (c.yard38.wait or c.pave38.wait))) and (c.map~=X.World.Instance.map or not home(c.map) or not c.map.NoFog or c.n~=num(X.GridMgr.Inst.Size) or c.n*c.n~=num(X.GridMgr.Inst.GridCount)) then
  error("map changed during verification")
 end
 if c.map~=X.World.Instance.map or not home(c.map) then return finish("地圖或無極已變動，已停止。") end
 if c.verify35 then confirm35(c) return end
 if c.pending37 then confirm37(c) return end
 if c.transplant and (c.n~=num(X.GridMgr.Inst.Size) or c.n*c.n~=num(X.GridMgr.Inst.GridCount)) then error("size changed") end
 if c.wild27 then
  if c.n~=num(X.GridMgr.Inst.Size) or c.n*c.n~=num(X.GridMgr.Inst.GridCount) then
   return finish("地圖資料已變，已停止。")
  end
  if c.fogWait~=nil then
   if c.map.NoFog then
    c.fogWait=nil
    c.now="已揭霧，正在預覽"
   else
    if c.fogWait==0 then
     local ok=pcall(function() c.map:SetNoFog() end)
     if not ok then return finish("揭霧呼叫失敗，未清場。") end
    elseif c.fogWait>=120 then
     return finish("遊戲未確認揭霧，已停止。未清場。")
    end
    c.fogWait=c.fogWait+1
    c.now="等候遊戲確認揭霧 "..c.fogWait.."/120"
    return
   end
  end
  if not c.map.NoFog then return finish("揭霧狀態已變，已停止。") end
  if not c.scanned then
   local ok,err=coroutine.resume(c.co)
   if not ok then error(err) end
   if coroutine.status(c.co)~="dead" then return end
   c.co=nil c.scanned=true c.complete=true
   M.pending27=c
   return finish("預覽完成，未清除。")
  end
  if c.wait30 then
   if not verify30(c) then return end
   c.index=c.index+1
   c.now="已核對 "..(c.index-1).." 項"
   return
  end
  if c.rest29 and c.rest29>0 then c.rest29=c.rest29-1 return end
  if c.deep29 then target30(c,nil,"查附近人物") end
  danger(c)
  for i=1,16 do
   local animal=c.index<=#c.animals
   local r=animal and c.animals[c.index] or c.flora[c.index-#c.animals]
   if not r then return finish("清場結束，未建造。") end
   if c.deep29 then target30(c,r,animal and "野獸遷移" or "物件複查") end
   if c.deep29 and not animal then
    local apply=c.fast32 and apply33 or apply29
    local good,why=apply(c,r)
    if c.wait30 then return end
    if not good then
     if why=="佔位" and (r.retry or 0)<2 then
      r.retry=(r.retry or 0)+1
      c.flora[#c.flora+1]=r
      c.rest29=12
     else
      c.skipped=c.skipped+1
      c.notes[#c.notes+1]=r.name.."("..r.h.x..","..r.h.y..") "..why
     end
    end
   elseif not apply27(c,r,animal) then c.skipped=c.skipped+1 end
   c.index=c.index+1
   if c.deep29 then target30(c,nil,"下一項") end
   if c.rest29 and c.rest29>0 then c.now="等候佔位複查" return end
  end
  c.now="清場中 "..(c.index-1).."/"..(#c.animals+#c.flora)
  return
 end
 if not c.scanned then
  local ok,err=coroutine.resume(c.co)
  if not ok then error(err) end
  if coroutine.status(c.co)~="dead" then return end
  c.scanned=true c.co=nil
  if not c.build then
   if c.transplant then M.survey35={alt41=c.alt41,snap41=c.snap41,brush=c.yard38.by,map=c.map,n=c.n,water=c.water35,enemies=c.approve36,sites=c.sites37,alt=c.altWater37,cuts=c.altCut37} end
   return finish("驗收完成，未動工。")
  end
  if #c.work==0 and #c.q39.rows==0 and not (c.transplant and (#c.yard38.list>0 or #c.pave38.q>0)) then return finish(c.clear and "無可清區，未動工。" or "沒有待建區，未動工。") end
  -- Preserve survey reservations. Drain fixed jobs and all their retries before wonders.
  if c.scope=="all" and not c.clear then
   local fixed={}
   c.later37={}
   for _,j in ipairs(c.work) do
    local queue=j.group=="wonders" and c.later37 or fixed
    queue[#queue+1]=j
   end
   c.work=fixed
  end
  c.now="已預檢，準備揭霧及複查"
  return
 end
 if not c.strict then
  if not c.map.NoFog then c.map:SetNoFog() end
  c.strict=true
  return
 end
 if not c.map.NoFog then return finish("未能確認揭霧，已停止。") end
 if c.transplant then
  if sweepStep38(c) then return end
  if c.roadCo38 then
   local ok,err=coroutine.resume(c.roadCo38)
   if not ok then error(err) end
   if coroutine.status(c.roadCo38)=="dead" then c.roadCo38=nil end
   return
  end
  if paveStep38(c) then return end
  if not c.work[c.index] and c.later37 and #c.backlog40>0 then
   c.round40=c.round40+1
   c.work=c.backlog40 c.index=1 c.backlog40={}
   c.delay=48
   c.now="等候自動補建 第"..c.round40.."/4輪"
   return
  end
  if not c.patch40 and not c.work[c.index] and c.later37 and not c.connected38 then
   c.connected38=true
   c.roadCo38=coroutine.create(function() roads38(c) end)
   return
  end
 end
 if c.delay and c.delay>0 then c.delay=c.delay-1 return end
 if not c.work[c.index] and c.later37 then
  c.work=c.later37 c.later37=nil c.index=1
 end
 local j=c.work[c.index]
 if not j and not c.clear then
  if roofs40(c) then return end
  if audit39(c) then return end
  verifyWonders40(c)
  local q=c.q39
  if q.waiting+q.unknown+q.text+q.roofFail>0 or q.special then
   return finish("驗收有異常，勿覆蓋備份。")
  end
  if c.transplant and (c.built37.rooms+c.prior40.rooms<48 or c.built37.outer+c.prior40.outer<8 or
    c.checked40<3) then return finish("尚有缺項，請查看下方記錄。") end
  if c.roof40.kept>0 then return finish("建築已核對，另有保留屋頂。") end
  return finish(c.unread38 and "施工結束，材料總帳待核。" or "施工結束，已驗收。")
 end
 if not j then return finish(c.clear and "清場結束，沒有建造。" or "施工結束，略過區可稍後再查。") end
 c.job37=j.label
 c.now="複查 "..j.label
 c.trace37=j.parts[1] and (c.now.." "..j.parts[1][2]..point37(c,j.parts[1][1])) or c.now
 danger(c)
 if j.dug then
  for _,k in ipairs(j.dug) do
   if not c.map:CheckGridWalkAble(k,true) then
    j.refresh=(j.refresh or 0)+1
    if j.refresh<=3 then c.now="等候岩格更新 "..j.label return end
    inc(c,"清岩後不通") c.index=c.index+1 return
   end
  end
 end
 local p,why
 if j.cx then
  p,why=pick37(c,j)
  if not p then
   if not next37(c,j,why) then c.index=c.index+1 end
   return
  end
  if not j.claimed37 then claim37(c,j) j.claimed37=true end
  local r=p.rock[1] or p.grass[1]
  if r then
   if not clearOne37(c,j,r) and not next37(c,j,"清障目標有變") then c.index=c.index+1 end
   return
  end
 else p,why=check(c,j) end
 if c.patch40 and j.label=="院44" and not p and not j.delta31 and avoid41(why) then
  report44(c,j,why)
  if why=="草木待複查" and brush40(c,j) then return end
  -- Wait for transient occupancy before using a previously surveyed, still empty plot.
  if (j.retry or 0)>=3 then
   local alt,plan=alternate41(c,j,false)
   if alt then
    j,p,why=alt,plan,nil
    c.work[c.index]=j
   end
  end
 end
 if p and p.animal and #p.animal>0 then
  local r=p.animal[1]
  if not c.evict35[r.id] and relocate35(c,j,r) then
   c.evict35[r.id]=true c.now="移獸 "..j.label return
  end
  p=nil why="人物動物"
 end
 if p and p.water and #p.water>0 then
  if fill35(c,j,p.water[1].h) then c.now="填水 "..j.label return end
  if j.cx then if not next37(c,j,"水格已變") then c.index=c.index+1 end return end
  p=nil why="水格已變"
 end
 if p and #p.rock>0 then
  c.now="清岩 "..j.label
  if not j.understood and not j.dug then
   -- Deferred actor left. Capture the freshly inspected set and verify it on the next tick.
   j.understood={}
   for _,r in ipairs(p.rock) do j.understood[r.k]={r.id,r.name} end
   return
  end
  if quarry(c,j,p) then return end
  inc(c,"岩格有變")
 elseif c.clear and why=="無需清理" then
  if j.dug then c.done=c.done+1 end
 elseif p then
  c.now="施工 "..j.label
  if not perform(c,j,p) then return end
 elseif c.transplant and not j.cx and (temporary40(why) or
   (c.patch40 and j.label=="院44" and avoid41(why))) then
  if why=="草木待複查" and brush40(c,j) then return end
  j.retry40=true
  if (j.retry or 0)<12 then
   j.retry=(j.retry or 0)+1 c.work[#c.work+1]=j
   if #c.work-c.index<3 then c.delay=12 end
  elseif c.round40<4 then c.backlog40[#c.backlog40+1]=j
  else gap40(c,j,why) inc(c,why) end
 elseif (why=="人物動物" or why=="使用中") and (j.retry or 0)<(c.transplant and 12 or 2) then
  j.retry=(j.retry or 0)+1
  c.work[#c.work+1]=j
  if #c.work-c.index<3 then c.delay=12 end
 elseif why~="已有" then
  if why=="水域" and c.transplant then noteWater36(c,j) end
  gap40(c,j,why) reportSite37(c,j,why) inc(c,why)
 end
 c.index=c.index+1
end
function M:OnStep(dt)
 if not dt or dt<=0 or (GameMain.IsLoading and GameMain:IsLoading()) then return end
 if self.repair42 then
  local ok=pcall(self.RepairStep42,self)
  if not ok then self.repair42=nil self.last="修復中斷。請重讀測試副本。" end
  return
 end
 if self.active then
  local ok,err=pcall(step,self.active)
  if not ok and self.active then
   local c=self.active
   self.debug22=tostring(err)
   if c.deep29 and c.build then
    local n=c.actual
    local stage=c.stage30 or "檢查地圖"
    local why=tostring(err):gsub("^.*:%d+: ",""):gsub("[<>%c]"," "):gsub("[^ -~]","?"):sub(1,48)
    c.failure30=table.concat({"已中斷，勿存檔，重讀備份。",
     c.mode30.." 第"..c.index.."/"..(#c.animals+#c.flora).."項",
     stage.." "..(c.subject30 or ""),why,
     "已核對 移獸"..c.moved.." 清箱"..c.deleted32.." 植物"..n.flora.." 岩"..n.rock.." 礦"..n.ore.." 略過"..c.skipped},"\n")
   end
   if c.build and not c.wild27 then
    local detail=tostring(err):gsub("[<>%c]"," ")
    local line=detail:match(":(%d+):")
    detail=detail:gsub("^.-:%d+: *","")
    if detail=="grid change not confirmed" then detail="地圖格更新逾時" end
    if #detail>80 then detail=detail:sub(1,80):gsub("[\194-\244][\128-\191]*$","").."…" end
    c.failure37=(c.trace37 or c.now).."\n"..(line and "行"..line.." " or "")..detail
    c.now="施工"
   end
   if c.verify35 and not c.failure37 then
    local v=c.verify35
    c.now=v.kind.."未核實 ("..v.x..","..v.y..") "
   end
   finish(c.now.."中斷，"..(c.strict and "勿存檔，重讀備份。" or "尚未施工。"))
  end
 elseif not self.loaded and not self.revealed and (self.tick or 0)<120 then
  self.tick=(self.tick or 0)+1
  if self.tick%10==0 then pcall(function()
   local w=X.World.Instance
   if num(w.DayCount)==0 and home(w.map) then
    if not w.map.NoFog then w.map:SetNoFog() end
    self.revealed=true
   end
  end) end
 end
end
function M:OnSave() return {interrupted=self.repair42~=nil or (self.active~=nil and self.active.build)} end
function M:OnLoad(d) self.plan42=nil self.repair42=nil self.work41=nil self.pending27=nil self.details29=nil self.jade26=nil self.survey35=nil
 self.loaded=true self.active=nil self.last=d and d.interrupted and "讀檔後已停工，請重新驗收。" or nil
end
function M:OnAfterLoad() self.plan42=nil self.repair42=nil self.work41=nil self.pending27=nil self.details29=nil self.jade26=nil self.survey35=nil self.loaded=true self.active=nil end
function M:OnLeave() self.plan42=nil self.repair42=nil self.work41=nil self.pending27=nil self.details29=nil self.jade26=nil self.survey35=nil self.active=nil self.last=nil self.tick=0 self.loaded=false self.revealed=false self.debug22=nil end

-- Share the original directions and footprints without starting a clearance job.
function M:Layout65(map)
 local g=X.GridMgr.Inst
 assert(map==X.World.Instance.map and num(g.Size)==192 and num(g.GridCount)==36864 and home(map))
 local c={map=map,g=g,n=192,o=34,scope="all",fixed={},res={}}
 layouts(c)
 return c.fixed
end

-- Reuse the gate's hollow collider lookup. The caller has proved the
-- footprint was empty. Only inspect newly placed structures for pending
-- materials. Never remove delivery or manufacturing orders here.
function M:Gate65(map,j,b,owner)
 assert(self.remodel65 and self.remodel65==owner and map==X.World.Instance.map)
 return gate39({map=map,T=X.g_emThingType},{j=j,i=1},b)
end
function M:Delivery65(b,owner)
 assert(self.remodel65 and self.remodel65==owner and b.IsValid and b.IsPlayerThing==true)
 if b.CheckCommandSingle and b:CheckCommandSingle("Build",false) then return false end
 if not b.Bag then return not (type(b.WaittingItem)=="string" and b.WaittingItem:find("%S")) end
 return inspect39(b)=="clear"
end
