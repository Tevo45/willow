with Ada.Containers.Doubly_Linked_Lists;

with Raylib;

with Willow.Window; use Willow.Window;

package Willow.Workspace is
   package Window_Lists is new Ada.Containers.Doubly_Linked_Lists (Element_Type => Willow.Window.Window);

   type Workspace is record
      Drag_Start  : Raylib.Vector2;
      Is_Dragging : Boolean;

      Windows : Window_Lists.List;
   end record;

   function Make return Workspace;

   procedure Process (W : in out Workspace);
   procedure Render (W : Workspace);
end Willow.Workspace;
