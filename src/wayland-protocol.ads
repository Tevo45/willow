with Ada.Streams.Stream_IO; use Ada.Streams.Stream_IO;

with Wayland.Read_Primitive;

package Wayland.Protocol is
   type Byte is mod 2**8;
   type Int is range -2**31 .. 2**31-1;
   type Fixed is delta 2.0 ** (-8) range -2.0 ** 23 .. 2.0 ** 23 - (2.0 ** (-8));
   type Uint is mod 2**32;
   type Object_Id is new Uint;

   type Byte_Array is Array (Uint range <>) of Byte;

   function Read_Int is new Read_Primitive (T => Int);
   function Read_Uint is new Read_Primitive (T => Uint);
   function Read_Fixed is new Read_Primitive (T => Fixed);
   function Read_Object_Id is new Read_Primitive (T => Object_Id);

   --  function Read_String (S : Stream_Access) return String;
   function Read_Array (S : Stream_Access) return Byte_Array;
end Wayland.Protocol;
