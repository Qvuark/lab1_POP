import java.util.concurrent.CountDownLatch;
import java.util.Random;

public class Main {
    public static void main(String[] args) {
        
        int threadCount = 6;
        CountDownLatch latch = new CountDownLatch(1);
        Random random = new Random();

        MainThread[] threads = new MainThread[threadCount];
        int[] durations = new int[threadCount];

        for (int i = 0; i < threadCount; i++) {
            int id = i + 1;
            int step = id + 1;
            
            durations[i] = random.nextInt(26) + 5; 
            
            threads[i] = new MainThread(id, step, latch);
        }
        BreakThread controller = new BreakThread(threads, durations, latch);
        new Thread(controller).start();

        for (int i = 0; i < threadCount; i++) {
            threads[i].start();
        }

        latch.countDown();
    }
}