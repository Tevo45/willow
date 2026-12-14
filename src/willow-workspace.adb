with Ada.Text_IO;

package body Willow.Workspace is
   function Make return Workspace is
   begin
      return (Is_Dragging => False, Drag_Start => (others => <>));
   end Make;

   procedure Rectangle_Bounds
     (V1, V2         : Raylib.Vector2;
      Position, Size : out Raylib.Vector2)
   is
   begin
      Position :=
        (X => Float'Min (V1.X, V2.X),
         Y => Float'Min (V1.Y, V2.Y));
      Size :=
        (X => Float'Max (V1.X, V2.X) - Position.X,
         Y => Float'Max (V1.Y, V2.Y) - Position.Y);
   end Rectangle_Bounds;

   procedure Commit_Window (W : in out Workspace; Position, Size : Raylib.Vector2) is
      use Ada.Text_IO;
   begin
      Put_Line ("Would commit a window here!");
   end Commit_Window;

   function Is_Beyond_Minimum_Size (Size : Raylib.Vector2) return Boolean is
   begin
      return Size.X > 16.0 and Size.Y > 16.0;
   end Is_Beyond_Minimum_Size;

   procedure Process (W : in out Workspace) is
   begin
      if Raylib.Is_Mouse_Button_Pressed (Raylib.Right) then
         W.Is_Dragging := True;
         W.Drag_Start := Raylib.Get_Mouse_Position;
      elsif W.Is_Dragging and Raylib.Is_Mouse_Button_Pressed (Raylib.Left) then
         W.Is_Dragging := False;
      elsif not Raylib.Is_Mouse_Button_Down (Raylib.Right) then
         if W.Is_Dragging then
            declare
               Position, Size : Raylib.Vector2;
            begin
               Rectangle_Bounds (W.Drag_Start, Raylib.Get_Mouse_Position, Position, Size);
               if Is_Beyond_Minimum_Size (Size) then
                  Commit_Window (W, Position, Size);
               end if;
            end;
         end if;

         W.Is_Dragging := False;
      end if;
   end Process;

   procedure Render (W : Workspace) is
   begin
      Raylib.Clear_Background (Raylib.Colors.White);

      if W.Is_Dragging then
         declare
            Position, Size : Raylib.Vector2;
         begin
            Rectangle_Bounds (W.Drag_Start, Raylib.Get_Mouse_Position, Position, Size);
            Raylib.Draw_Rectangle_V (Position, Size, Raylib.Colors.Black);
         end;
      end if;
   end Render;
end Willow.Workspace;
