package java.awt;

public class Dimension implements java.io.Serializable {
    public int width,height;
    public Dimension(){}
    public Dimension(int w,int h){width=w;height=h;}
    public void setSize(int w,int h){width=w;height=h;}
    public double getWidth(){return width;}
    public double getHeight(){return height;}
    public String toString(){return "Dimension["+width+"x"+height+"]";}
}
