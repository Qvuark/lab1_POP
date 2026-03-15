import java.util.concurrent.CountDownLatch;

public class MainThread extends Thread {
    private final int id;
    private final int step; 
    private final CountDownLatch latch;
    
    private volatile boolean canStop = false;

    public MainThread(int id, int step, CountDownLatch latch) {
        this.id = id;             
        this.step = step;         
        this.latch = latch;       
    }

    public void stopThread() {
        this.canStop = true;
    }

    @Override
    public void run() {
        try {
            latch.await(); 
        } catch (InterruptedException e) {}

        long sum = 0;         
        long count = 0;       
        long currentNum = 0;  
        
        do {
            sum += currentNum;
            currentNum += step;   
            count++;              
        } while (!canStop); 
        
        System.out.println("Потік " + id + " | Сума: " + sum + " | Кількість доданків: " + count);
    }
}