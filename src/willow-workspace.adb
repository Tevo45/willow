with Ada.Text_IO;

package body Willow.Workspace is
   function Make return Workspace is
   begin
      return
        (Drag_Start  => (others => <>),
         Is_Dragging => False,

         Windows => Window_Lists.Empty_List);
   end Make;

   function Rectangle_For (V1, V2 : Raylib.Vector2) return Raylib.Rectangle is
      X : Float := Float'Min (V1.X, V2.X);
      Y : Float := Float'Min (V1.Y, V2.Y);
   begin
      return
        (X      => X,
         Y      => Y,
         Width  => Float'Max (V1.X, V2.X) - X,
         Height => Float'Max (V1.Y, V2.Y) - Y);
   end Rectangle_For;

   procedure Commit_Window (W : in out Workspace; Bounds : Raylib.Rectangle) is
      use Ada.Text_IO;
   begin
      W.Windows.Append (Make (Bounds, "Window " & Integer'Image (Integer (W.Windows.Length) + 1)));
   end Commit_Window;

   function Is_Beyond_Minimum_Size (Bounds : Raylib.Rectangle) return Boolean is
   begin
      return Bounds.Width > 16.0 and Bounds.Height > 16.0;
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
               Bounds : Raylib.Rectangle := Rectangle_For (W.Drag_Start, Raylib.Get_Mouse_Position);
            begin
               if Is_Beyond_Minimum_Size (Bounds) then
                  Commit_Window (W, Bounds);
               end if;
            end;
         end if;

         W.Is_Dragging := False;
      end if;
   end Process;

   -- TODO: window actions (move, resize)
   -- TODO: scrolling workspace
   -- TODO: window hit-testing

   procedure Render (W : Workspace) is
   begin
      Raylib.Clear_Background (Raylib.Colors.White);

      for Window of W.Windows loop
         Render (Window);
      end loop;

      if W.Is_Dragging then
         declare
            Bounds : Raylib.Rectangle := Rectangle_For (W.Drag_Start, Raylib.Get_Mouse_Position);
         begin
            Raylib.Draw_Rectangle_Lines_Ex (Bounds, 1.0, Raylib.Colors.Black);
         end;
      end if;
   end Render;
end Willow.Workspace;
