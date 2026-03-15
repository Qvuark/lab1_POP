using System;
using System.Threading;

class Program
{
    static void Main()
    {
        new Program().Start();
    }
    private CountdownEvent latch;
    void Start()
    {
        int threadCount = 6;
        latch = new CountdownEvent(1);
        Random random = new Random();

        Thread[] threads = new Thread[threadCount];
        int[] durations = new int[threadCount];
        bool[] canStopFlags = new bool[threadCount];

        for (int i = 0; i < threadCount; i++)
        {
            int id = i + 1;
            int step = id + 1;
            int sleepTime = random.Next(5, 31); 
            
            durations[i] = sleepTime;
            
            int index = i;
            
            threads[i] = new Thread(() => Calcuator(id, step, sleepTime, ref canStopFlags[index]));
        }

        new Thread(() => Controller(canStopFlags, durations)).Start();
        for (int i = 0; i < threadCount; i++)
        {
            threads[i].Start();
        }

        latch.Signal();
    }

    void Controller(bool[] canStopFlags, int[] durations)
    {
        latch.Wait(); 
        for (int sec = 1; sec <= 30; sec++)
        {
            Thread.Sleep(1000); 
            for (int i = 0; i < durations.Length; i++)
            {
                if (durations[i] == sec)
                {
                    canStopFlags[i] = true; 
                }
            }
        }
    }

    void Calcuator(int id, int step, int sleepTime, ref bool canStop)
    {
        latch.Wait(); 
        long sum = 0;
        long count = 0;
        long currentNum = 0;

        do
        {
            sum += currentNum;
            currentNum += step;
            count++;
        } while (!canStop);

        Console.WriteLine($"Потік {id} (завдання: {sleepTime} сек) | Сума: {sum} | Кількість доданків: {count}");
    }
}