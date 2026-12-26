with System;

with Ada.IO_Exceptions;
with Ada.Text_IO;
with Ada.Tags;

with GNAT.Formatted_String;

package body Wayland.Protocol is
   Element_Size : constant Integer := Stream_Element'Size / System.Storage_Unit;

   procedure Raise_With_Errno is
   begin
      raise Ada.IO_Exceptions.Device_Error
        with GNAT.OS_Lib.Errno_Message (GNAT.OS_Lib.Errno, "Unknown error");
   end Raise_With_Errno;

   procedure Register (Stream : in out Wayland_Stream_Type; Object : Object_Arc.Arc) is
      use Ada.Text_IO;
   begin
      if Stream.Trace then
         Stream.Last_Direction := Undefined;
         New_Line;
         Put (Object.Value.Id'Image & " => " & Ada.Tags.External_Tag (Object.Value'Tag));
      end if;

      Stream.Objects.Insert (Object.Value.Id, Object);
   end Register;

   procedure Register (Stream : in out Wayland_Stream_Type; Object : Wayland_Object_Access) is
   begin
      Stream.Register (Object_Arc.Make (Object));
   end Register;

   procedure Unregister (Stream : in out Wayland_Stream_Type; Id : Object_Id) is
   begin
      Stream.Objects.Exclude (Id);
   end Unregister;

   function Allocate (Stream : in out Wayland_Stream_Type) return Object_Id is
   begin
      Stream.Last_Id := Stream.Last_Id + 1;
      return Stream.Last_Id;
   end Allocate;

   procedure Process (Stream : Wayland_Stream_Access) is
      use Ada.Text_IO;

      S : Stream_Access renames Stream_Access (Stream);

      Id       : Object_Id      := Read_Object_Id (S);
      Receiver : Object_Arc.Arc := Stream.Objects.Element (Id);
      Opcode   : Word           := Read_Word (S);
      Length   : Word           := Read_Word (S);
   begin
      --  TODO: skip `Length` if the object doesn't exist
      Receiver.Value.Dispatch (Length, Opcode);

      if Stream.Trace then
         New_Line;
      end if;
   end Process;

   procedure Trace_Bytes
     (Stream    : in out Wayland_Stream_Type;
      Item      : Stream_Element_Array;
      Last      : Stream_Element_Offset;
      Direction : Direction_Type)
   is
      use Ada.Text_IO;
      use GNAT.Formatted_String;
   begin
      if Direction /= Stream.Last_Direction then
         New_Line;
         case Direction is
            when Input  => Put ("<- ");
            when Output => Put ("-> ");
            when others => null;
         end case;
         Stream.Last_Direction := Direction;
      end if;

      for I in Item'First .. Last loop
         Put (-(+"%02x " & Integer (Item (I))));
      end loop;
   end Trace_Bytes;

   overriding procedure Read
     (Stream : in out Wayland_Stream_Type;
      Item   : out Stream_Element_Array;
      Last   : out Stream_Element_Offset)
   is
      Bytes_Read : Integer := GNAT.OS_Lib.Read (Stream.Socket, Item'Address, Item'Length * Element_Size);
   begin
      if Bytes_Read < 0 then
         Raise_With_Errno;
      end if;

      Last := Stream_Element_Offset (Bytes_Read / Element_Size) + Item'First - 1;

      if Stream.Trace then
         Trace_Bytes (Stream, Item, Last, Input);
      end if;
   end Read;

   overriding procedure Write
     (Stream : in out Wayland_Stream_Type;
      Item   : Stream_Element_Array)
   is
      Bytes_To_Write : Integer := Item'Length * Element_Size;
      Bytes_Written  : Integer := GNAT.OS_Lib.Write (Stream.Socket, Item'Address, Bytes_To_Write);
   begin
      if Bytes_Written /= Bytes_To_Write then
         Raise_With_Errno;
      end if;

      if Stream.Trace then
         Trace_Bytes (Stream, Item, Stream_Element_Offset (Bytes_Written / Element_Size), Output);
      end if;
   end Write;

   function Initial_Id_For_Role (Role : Stream_Role) return Object_Id is
   begin
      case Role is
         when Client_Stream =>
            return 0;

         when Server_Stream =>
            return 16#FF000000#;
      end case;
   end Initial_Id_For_Role;

   function Make (Socket : File_Descriptor; Role : Stream_Role) return Wayland_Stream_Owner is
   begin
      return Stream_Reference.Make
        (new Wayland_Stream_Type'
           (Root_Stream_Type with
            Role           => Role,
            Socket         => Socket,
            Objects        => Object_Maps.Empty_Map,
            Last_Id        => Initial_Id_For_Role (Role),
            Trace          => False,
            Last_Direction => Undefined));
   end Make;

   function Read_String (S : Stream_Access) return String is
      Length  : Uint := Read_Uint (S);
      Padding : Uint := (4 - (Length mod 4)) mod 4;
      Data    : String (1 .. Natural (Length));
      Junk    : Byte;
   begin
      String'Read (S, Data);

      for I in 1 .. Padding loop
         Byte'Read (S, Junk);
      end loop;

      return Data;
   end Read_String;

   function Read_Byte_Array (S : Stream_Access) return Byte_Array is
      Length  : Uint := Read_Uint (S);
      Padding : Uint := (4 - (Length mod 4)) mod 4;
      Junk    : Byte;
   begin
      if Length = 0 then
         return (1 .. 0 => 0);
      end if;

      declare
         Data : Byte_Array (0 .. Length - 1) := (others => 0);
      begin
         Byte_Array'Read (S, Data);

         for I in 1 .. Padding loop
            Byte'Read (S, Junk);
         end loop;

         return Data;
      end;
   end Read_Byte_Array;

   generic
      type Element_Type is private;
      type Index_Type is (<>);
      type Array_Type is array (Index_Type range <>) of Element_Type;
   procedure Write_Aggregate (S : Stream_Access; Value : Array_Type);

   procedure Write_Aggregate (S : Stream_Access; Value : Array_Type) is
      Padding : Uint := (4 - (Value'Length mod 4)) mod 4;
   begin
      Write_Uint (S, Value'Length);
      Array_Type'Write (S, Value);

      for I in 1 .. Padding loop
         Byte'Write (S, 0);
      end loop;
   end Write_Aggregate;

   procedure Write_String (S : Stream_Access; Value : String) is
      procedure Impl is new Write_Aggregate (Character, Positive, String);
   begin
      Impl (S, Value);
   end Write_String;

   procedure Write_Array (S : Stream_Access; Value : Byte_Array) is
      procedure Impl is new Write_Aggregate (Byte, Uint, Byte_Array);
   begin
      Impl (S, Value);
   end Write_Array;

   function Read_File_Descriptor (S : Wayland_Stream_Access) return File_Descriptor is
      function read_fd (socket : File_Descriptor) return File_Descriptor
        with Import => True, Convention => C, External_Name => "willow__read_fd";

      Descriptor : File_Descriptor := read_fd (S.Socket);
   begin
      if Descriptor < 0 then
         Raise_With_Errno;
      end if;

      return Descriptor;
   end Read_File_Descriptor;

   procedure Write_File_Descriptor (S : Wayland_Stream_Access; Value : File_Descriptor) is
      function write_fd (socket, fd : File_Descriptor) return Int
        with Import => True, Convention => C, External_Name => "willow__write_fd";
   begin
      if write_fd (S.Socket, Value) < 0 then
         Raise_With_Errno;
      end if;
   end Write_File_Descriptor;

   procedure Raise_Unrecognized_Opcode (Object : in out Wayland_Object'Class; Opcode : Word) is
   begin
      raise Unrecognized_Opcode
        with "Object =>" & Object.Id'Image & " (" & Ada.Tags.External_Tag (Object'Tag) & "), Opcode =>" & Opcode'Image;
   end Raise_Unrecognized_Opcode;

   function Object_Allocator (Stream : Wayland_Stream_Access) return Object_Arc.Arc is
      Value : Wayland_Object_Access := new Object_Type;
      Arc   : Object_Arc.Arc;
   begin
      Value.Id     := Stream.Allocate;
      Value.Stream := Stream;

      Arc := Object_Arc.Make (Value);

      Stream.Register (Arc);

      return Arc;
   end Object_Allocator;
end Wayland.Protocol;
