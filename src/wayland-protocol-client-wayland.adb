with Ada.Streams.Stream_IO; use Ada.Streams.Stream_IO;

package body Wayland.Protocol.Client.Wayland is
   procedure Sync (Object : in out Wl_Display; Callback : Object_Id) is
   begin
      null;                             --  TODO: write request
   end Sync;

   procedure Get_Registry (Object : in out Wl_Display; Registry : Object_Id) is
   begin
      null;                             --  TODO: ditto
   end Get_Registry;

   overriding procedure Dispatch (Object : in out Wl_Display; Length : Uint; Opcode : Uint) is
      Self   : Wl_Display'Class renames Wl_Display'Class (Object);
      Stream : Stream_Access    renames Stream_Access (Object.Stream);
   begin
      case Opcode is
         when 2 =>
            Self.Error (Read_Object_Id (Stream), Read_Uint (Stream), Read_String (Stream));

         when 3 =>
            Self.Delete_Id (Read_Uint (Stream));

         when others =>
           raise Unrecognized_Opcode;
      end case;
   end Dispatch;
end Wayland.Protocol.Client.Wayland;
