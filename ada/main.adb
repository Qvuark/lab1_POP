with Ada.Text_IO; use Ada.Text_IO;
with System.Multiprocessors;
with Ada.Numerics.Discrete_Random;

procedure Main is

   Cores : constant Integer := Integer (System.Multiprocessors.Number_Of_CPUs);

   protected Barrier is
      entry Wait;
      procedure Open;
   private
      Is_Open : Boolean := False;
   end Barrier;

   protected body Barrier is
      entry Wait when Is_Open is
      begin
         null;
      end Wait;

      procedure Open is
      begin
         Is_Open := True;
      end Open;
   end Barrier;

   type Stop_Flag is new Boolean;
   pragma Atomic (Stop_Flag);
   pragma Volatile (Stop_Flag);
   type Flag_Array is array (1 .. Cores) of Stop_Flag;
   Can_Stop : Flag_Array := (others => False);

   type Duration_Array is array (1 .. Cores) of Integer;
   Durations : Duration_Array;

   subtype Random_Range is Integer range 1 .. 30;
   package Random_Seconds is new Ada.Numerics.Discrete_Random (Random_Range);
   G : Random_Seconds.Generator;

   task type Controller_Task;

   task body Controller_Task is
   begin
      Barrier.Wait;
      
      for Sec in 1 .. 30 loop
         delay 1.0;
         
         for I in 1 .. Cores loop
            if Durations (I) = Sec then
               Can_Stop (I) := True;
            end if;
         end loop;
      end loop;
   end Controller_Task;

   task type Worker is
      entry Start (Id : in Integer; Step_Val : in Integer; Work_Sec : in Integer);
   end Worker;

   task body Worker is
      My_Id : Integer;
      My_Step : Integer;
      My_Sec : Integer;
      Sum : Long_Long_Integer := 0;
      Count : Long_Long_Integer := 0;
      Current_Num : Long_Long_Integer := 0;
   begin
      accept Start (Id : in Integer; Step_Val : in Integer; Work_Sec : in Integer) do
         My_Id := Id;
         My_Step := Step_Val;
         My_Sec := Work_Sec;
      end Start;

      Barrier.Wait;
      
      loop
         Sum := Sum + Current_Num;
         Current_Num := Current_Num + Long_Long_Integer (My_Step);
         Count := Count + 1;
         
         exit when Boolean(Can_Stop (My_Id));
      end loop;

      Put_Line ("Потік" & Integer'Image(My_Id) & " (завдання: " & Integer'Image(My_Sec) & " сек) | Сума:" & Long_Long_Integer'Image(Sum) & " | Кількість:" & Long_Long_Integer'Image(Count));
   end Worker;

begin
   Random_Seconds.Reset (G);
   Put_Line (">>> Стартуємо " & Integer'Image(Cores) & " потоків. Керуючий потік буде їх зупиняти по черзі...");

   declare
      Workers : array (1 .. Cores) of Worker;
      C : Controller_Task;
   begin
      for I in 1 .. Cores loop
         Durations(I) := Random_Seconds.Random(G);
         Workers(I).Start (I, I + 1, Durations(I));
      end loop;
      
      Barrier.Open;
   end;
   
end Main;
