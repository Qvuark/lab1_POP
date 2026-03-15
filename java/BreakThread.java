import java.util.concurrent.CountDownLatch;

public class BreakThread implements Runnable {
    private final MainThread[] threads; 
    private final int[] durations;      
    private final CountDownLatch latch;
    
    public BreakThread(MainThread[] threads, int[] durations, CountDownLatch latch) {
        this.threads = threads;
        this.durations = durations;
        this.latch = latch;
    }
    
    @Override
    public void run() {
        try {
            latch.await(); 
        } catch (InterruptedException e) {}

        for (int sec = 1; sec <= 30; sec++) {
            
            for (int i = 0; i < threads.length; i++) {
                if (durations[i] == sec) {
                    threads[i].stopThread(); 
                }
            }
            try {
                Thread.sleep(1000);
            } catch (InterruptedException e) {}
        }
    }
}
