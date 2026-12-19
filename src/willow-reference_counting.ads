with Ada.Finalization;

with System.Atomic_Operations.Integer_Arithmetic;

--  Why isn't this on the standard library?

generic
   type Element_Type (<>) is limited private;
   type Element_Access is access Element_Type;
package Willow.Reference_Counting is
   type Counter is new Natural with Atomic;
   type Counter_Access is access Counter;

   package Counter_Arithmetic is
      new System.Atomic_Operations.Integer_Arithmetic (Atomic_Type => Counter);

   type Arc is new Ada.Finalization.Controlled with record
      Value      : Element_Access;
      References : Counter_Access;
   end record;

   function Make (Value : Element_Access) return Arc;

   overriding procedure Adjust (E : in out Arc);
   overriding procedure Finalize (E : in out Arc);
end Willow.Reference_Counting;
