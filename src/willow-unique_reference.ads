with Ada.Finalization;

generic
   type Element_Type (<>) is limited private;
   type Element_Access is access Element_Type;
package Willow.Unique_Reference is
   type Reference is new Ada.Finalization.Limited_Controlled with record
      Value : Element_Access;
   end record;

   function Make (Value : Element_Access) return Reference;

   overriding procedure Finalize (E : in out Reference);
end Willow.Unique_Reference;
