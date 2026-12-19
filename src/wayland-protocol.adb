with System;

with Ada.IO_Exceptions;

package body Wayland.Protocol is
   Element_Size : constant Integer := Stream_Element'Size / System.Storage_Unit;

   overriding procedure Read
     (Stream : in out Wayland_Stream_Type;
      Item   : out Stream_Element_Array;
      Last   : out Stream_Element_Offset)
   is
      Bytes_Read : Integer := GNAT.OS_Lib.Read (Stream.Socket, Item'Address, Item'Length * Element_Size);
   begin
      if Bytes_Read < 0 then
         raise Ada.IO_Exceptions.Device_Error
           with GNAT.OS_Lib.Errno_Message (GNAT.OS_Lib.Errno, "Unknown error");
      end if;

      Last := Stream_Element_Offset (Bytes_Read / Element_Size) + Item'First - 1;
   end Read;

   overriding procedure Write
     (Stream : in out Wayland_Stream_Type;
      Item   : Stream_Element_Array)
   is
      Bytes_To_Write : Integer := Item'Length * Element_Size;
      Bytes_Written  : Integer := GNAT.OS_Lib.Write (Stream.Socket, Item'Address, Bytes_To_Write);
   begin
      if Bytes_Written /= Bytes_To_Write then
         raise Ada.IO_Exceptions.Device_Error
           with GNAT.OS_Lib.Errno_Message (GNAT.OS_Lib.Errno, "Unknown error");
      end if;
   end Write;

   function Make (Socket : File_Descriptor) return Wayland_Stream_Type is
   begin
      return (Root_Stream_Type with Socket => Socket, Objects => Object_Maps.Empty_Map);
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

   function Read_Array (S : Stream_Access) return Byte_Array is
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
   end Read_Array;

   function Read_File_Descriptor (S : Wayland_Stream_Access) return File_Descriptor is
      function read_fd (socket : File_Descriptor) return File_Descriptor
        with Import => True, Convention => C, External_Name => "willow__read_fd";

      Descriptor : File_Descriptor := read_fd (S.Socket);
   begin
      if Descriptor < 0 then
         raise Ada.IO_Exceptions.Device_Error;
      end if;

      return Descriptor;
   end Read_File_Descriptor;
end Wayland.Protocol;
