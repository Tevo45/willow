with Ada.Unchecked_Deallocation;

package body Willow.Unique_Reference is
   function Make (Value : Element_Access) return Reference is
   begin
      return (Ada.Finalization.Limited_Controlled with Value => Value);
   end Make;

   overriding procedure Finalize (E : in out Reference) is
      procedure Free_Element is new Ada.Unchecked_Deallocation
        (Object => Element_Type, Name => Element_Access);
   begin
      Free_Element (E.Value);
   end Finalize;
end Willow.Unique_Reference;
