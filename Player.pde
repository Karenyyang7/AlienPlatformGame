public class Player extends AnimatedSprite{
  boolean inPlace;
  PImage[] stand;
  PImage[] standLeft;
  PImage[] standRight;
  int lives = 3;
  public Player(PImage img, float scale){
    super(img, scale);
    direction = RIGHT_FACING;
    inPlace = true;
    stand = new PImage[1];
    stand[0] = loadImage("player_front.png");
    standLeft = new PImage[1];
    standLeft[0] = loadImage("player_left_walk1.png");
    standRight = new PImage[1];
    standRight[0] = loadImage("player_walk1.png");
    moveLeft = new PImage[2];
    moveLeft[0] = loadImage("player_left_walk1.png");
    moveLeft[1] = loadImage("player_left_walk2.png");
    moveRight = new PImage[2];
    moveRight[0] = loadImage("player_walk1.png");
    moveRight[1] = loadImage("player_walk2.png");
    currentImages = stand;
  }
  @Override
  public void updateAnimation(){
    inPlace = (change_x == 0 && change_y == 0);  
    super.updateAnimation();
    // TODO:
    // update inPlace variable: player is inPlace if it is not moving
    // in both direction.
    // call updateAnimation of parent class AnimatedSprite.


  }
  @Override
  public void selectDirection(){
    if(change_x > 0)
      direction = RIGHT_FACING;
    else if(change_x < 0)
      direction = LEFT_FACING;    
  }
  @Override
  public void selectCurrentImages(){
    // TODO: Some of the code is already given to you.
    // if direction is RIGHT_FACING
    //    if inPlace
    //       select standRight images
    //    else select moveRight images
    // else if direction is LEFT_FACING
    //    if inPlace
    //       select standLeft images
    //    else select moveLeft images
    if (direction == RIGHT_FACING) {
    if (inPlace) {
      currentImages = standRight;
    } else {
      currentImages = moveRight;
    }
  } else if (direction == LEFT_FACING) {
    if (inPlace) {
      currentImages = standLeft;
    } else {
      currentImages = moveLeft;
  }
}
}
}
