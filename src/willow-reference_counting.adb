with Ada.Unchecked_Deallocation;

package body Willow.Reference_Counting is
   function Make (Value : Element_Access) return Arc is
   begin
      return (Ada.Finalization.Controlled with Value => Value, References => new Counter'(1));
   end Make;

   procedure Destroy (E : in out Arc) is
      procedure Free_Counter is new Ada.Unchecked_Deallocation
        (Object => Counter, Name => Counter_Access);

      procedure Free_Element is new Ada.Unchecked_Deallocation
        (Object => Element_Type, Name => Element_Access);
   begin
      Free_Element (E.Value);
      Free_Counter (E.References);
   end Destroy;

   overriding procedure Adjust (E : in out Arc) is
   begin
      if E.References /= null then
         Counter_Arithmetic.Atomic_Add (E.References.all, 1);
      end if;
   end Adjust;

   overriding procedure Finalize (E : in out Arc) is
   begin
      if E.References /= null then
         declare
            Remaining : Counter := Counter_Arithmetic.Atomic_Fetch_And_Subtract (E.References.all, 1);
         begin
            if Remaining <= 1 then
               Destroy (E);
            end if;

            E.References := null;
         end;
      end if;
   end Finalize;
end Willow.Reference_Counting;
