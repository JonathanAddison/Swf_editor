package java.awt;

public class Point implements java.io.Serializable {
    public int x,y;
    public Point(){}
    public Point(int x,int y){this.x=x;this.y=y;}
    public void setLocation(int x,int y){this.x=x;this.y=y;}
    public double getX(){return x;}
    public double getY(){return y;}
    public String toString(){return "Point["+x+","+y+"]";}
}
