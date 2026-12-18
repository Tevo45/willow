package body Wayland.Protocol is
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
end Wayland.Protocol;
