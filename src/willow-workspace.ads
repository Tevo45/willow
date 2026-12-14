with Raylib;

package Willow.Workspace is
   type Workspace is record
      Drag_Start  : Raylib.Vector2;
      Is_Dragging : Boolean;
   end record;

   function Make return Workspace;

   procedure Process (W : in out Workspace);
   procedure Render (W : Workspace);
end Willow.Workspace;
