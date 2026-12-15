with Ada.Containers.Doubly_Linked_Lists;

with Raylib;

with Willow.Window; use Willow.Window;

package Willow.Workspace is
   package Window_Lists is new Ada.Containers.Doubly_Linked_Lists (Element_Type => Willow.Window.Window);

   type Workspace_Mode_Kind is (Still, Dragging, Scrolling);

   type Workspace_Mode (Kind : Workspace_Mode_Kind := Still) is record
      case Kind is
         when Dragging =>
            Drag_Start : Raylib.Vector2;
         when Scrolling =>
            From, Offset : Raylib.Vector2;
         when others =>
           null;
      end case;
   end record;

   type Workspace is record
      Mode    : Workspace_Mode;
      Windows : Window_Lists.List;
      Camera  : Raylib.Camera2D;
   end record;

   function Make return Workspace;

   procedure Process (W : in out Workspace);
   procedure Render (W : Workspace);
end Willow.Workspace;
