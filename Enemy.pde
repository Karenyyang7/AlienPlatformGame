// You only need to implement the update method of this class.

public class Enemy extends AnimatedSprite{
  float boundaryLeft, boundaryRight;
  public Enemy(PImage img, float scale, float bLeft, float bRight){
    super(img, scale);
    moveLeft = new PImage[2];
    moveLeft[0] = loadImage("bee_left.png");
    moveLeft[1] = loadImage("bee_move_left.png");
    moveRight = new PImage[2];
    moveRight[0] = loadImage("bee_right.png");
    moveRight[1] = loadImage("bee_move_right.png");  
    currentImages = moveRight;
    direction = RIGHT_FACING;
    boundaryLeft = bLeft;
    boundaryRight = bRight;
    change_x = 2;
  }
  void update(){
    super.update(); 
  if (getRight() >= boundaryRight) {
    setRight(boundaryRight);
    change_x *= -1;
  } else if (getLeft() <= boundaryLeft) {
    setLeft(boundaryLeft);
    change_x *= -1;
    // call update of Sprite(super)
    // if right side of spider >= right boundary
    //   fix by setting right side of spider to equal right boundary
    //   then change x-direction 
    // else if left side of spider <= left boundary
    //   fix by setting lfet side of spider to equal left boundary
    //   then change x-direction 
    if(getRight() >= boundaryRight){
      setRight(boundaryRight);
      change_x *= -1;
    }
  }
}
}
