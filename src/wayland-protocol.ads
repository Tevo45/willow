with Ada.Streams;           use Ada.Streams;
with Ada.Streams.Stream_IO; use Ada.Streams.Stream_IO;
with Ada.Containers.Ordered_Maps;

with Wayland.Read_Primitive;
with Wayland.Write_Primitive;

with Willow.Reference_Counting;

with GNAT.OS_Lib;

package Wayland.Protocol is
   subtype File_Descriptor is GNAT.OS_Lib.File_Descriptor;
   use type GNAT.OS_Lib.File_Descriptor;

   --  Primitive types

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

   procedure Write_Int is new Write_Primitive (T => Int);
   procedure Write_Uint is new Write_Primitive (T => Uint);
   procedure Write_Fixed is new Write_Primitive (T => Fixed);
   procedure Write_Object_Id is new Write_Primitive (T => Object_Id);

   function Read_String (S : Stream_Access) return String;
   function Read_Array (S : Stream_Access) return Byte_Array;

   procedure Write_String (S : Stream_Access; Value : String);
   procedure Write_Array (S : Stream_Access; Value : Byte_Array);

   type Wayland_Stream_Type;
   type Wayland_Stream_Access is access Wayland_Stream_Type'Class;

   function Read_File_Descriptor (S : Wayland_Stream_Access) return File_Descriptor;

   procedure Write_File_Descriptor (S : Wayland_Stream_Access; Value : File_Descriptor);

   --  Objects

   type Wayland_Object is abstract tagged limited record
      Id     : Object_Id;
      Stream : Wayland_Stream_Access;
   end record;

   type Wayland_Object_Access is access Wayland_Object'Class;

   Unrecognized_Opcode : exception;

   procedure Dispatch
     (Object : in out Wayland_Object;
      Length : Uint;
      Opcode : Uint) is abstract;

   --  Streams

   package Object_Arc is new Willow.Reference_Counting
     (Element_Type => Wayland_Object'Class, Element_Access => Wayland_Object_Access);

   use type Object_Arc.Arc;

   package Object_Maps is new Ada.Containers.Ordered_Maps
     (Key_Type => Object_Id, Element_Type => Object_Arc.Arc);

   type Wayland_Stream_Type is new Root_Stream_Type with record
      Socket  : File_Descriptor;
      Objects : Object_Maps.Map;
   end record;

   overriding procedure Read
     (Stream : in out Wayland_Stream_Type;
      Item   : out Stream_Element_Array;
      Last   : out Stream_Element_Offset);

   overriding Procedure Write
     (Stream : in out Wayland_Stream_Type;
      Item   : Stream_Element_Array);

   function Make (Socket : File_Descriptor) return Wayland_Stream_Type;
end Wayland.Protocol;
