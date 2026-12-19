with Ada.Streams;           use Ada.Streams;
with Ada.Streams.Stream_IO; use Ada.Streams.Stream_IO;

with Wayland.Read_Primitive;

with GNAT.OS_Lib;

package Wayland.Protocol is
   subtype File_Descriptor is GNAT.OS_Lib.File_Descriptor;
   use type GNAT.OS_Lib.File_Descriptor;

   type Wayland_Stream_Type is new Root_Stream_Type with record
     Socket : File_Descriptor;
   end record;

   type Wayland_Stream_Access is access Wayland_Stream_Type'Class;

   overriding procedure Read
     (Stream : in out Wayland_Stream_Type;
      Item   : out Stream_Element_Array;
      Last   : out Stream_Element_Offset);

   overriding Procedure Write
     (Stream : in out Wayland_Stream_Type;
      Item   : Stream_Element_Array);

   function Make (Socket : File_Descriptor) return Wayland_Stream_Type;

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

   function Read_String (S : Stream_Access) return String;
   function Read_Array (S : Stream_Access) return Byte_Array;

   function Read_File_Descriptor (S : Wayland_Stream_Access) return File_Descriptor;
end Wayland.Protocol;
