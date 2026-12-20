with Wayland.Protocol; use Wayland.Protocol;

package Wayland.Protocol.Client.Wayland is
   type Wl_Display is abstract new Wayland_Object with null record;

   procedure Sync (Object : in out Wl_Display; Callback : Object_Id);
   procedure Get_Registry (Object : in out Wl_Display; Registry : Object_Id);

   procedure Error (Object : in out Wl_Display; Registry : Object_Id; Code : Uint; Message : String) is abstract;

   type Error_Type is (Invalid_Object, Invalid_Method, No_Memory, Implementation);

   for Error_Type use
     (Invalid_Object => 0,
      Invalid_Method => 1,
      No_Memory      => 2,
      Implementation => 3);

   procedure Delete_Id (Object : in out Wl_Display; Id : Uint) is abstract;

   overriding procedure Dispatch (Object : in out Wl_Display; Length : Uint; Opcode : Uint);
end Wayland.Protocol.Client.Wayland;
