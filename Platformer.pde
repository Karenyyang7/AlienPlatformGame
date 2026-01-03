final static float MOVE_SPEED = 4.5;
final static float SPRITE_SCALE = 0.4;
final static float SPRITE_SIZE = 50;
final static float GRAVITY = 1;
final static float JUMP_SPEED = 13;

final static int NEUTRAL_FACING = 0;
final static int RIGHT_FACING = 1;
final static int LEFT_FACING = 2;

final static float WIDTH = SPRITE_SIZE * 16;
final static float HEIGHT = SPRITE_SIZE * 12;
final static float GROUND_LEVEL = HEIGHT - SPRITE_SIZE;

final static float RIGHT_MARGIN = 400;
final static float LEFT_MARGIN = 60;
final static float VERTICAL_MARGIN = 40;

Player player;
PImage snow, crate, red_brick, brown_brick, gold, bee, heartFull, heartHalf, heartEmpty;
ArrayList<Sprite> platforms;
ArrayList<Sprite> coins;
Enemy enemy1;
Enemy enemy2;

boolean isGameOver;
int numCoins;
int totalCoins;
float view_x = 0;
float view_y = 0;

void setup(){
  gold = loadImage("gold1.png");
  bee = loadImage("bee_move_right.png");
  red_brick = loadImage("red_brick.png");
  brown_brick = loadImage("brown_brick.png");
  crate = loadImage("crate.png");
  snow = loadImage("snow.png");
  heartFull = loadImage("hudHeart_full.png");
  heartEmpty = loadImage("hudHeart_empty.png");
  size(800, 600);
  imageMode(CENTER);
  PImage p = loadImage("player_front.png");
  player = new Player(p, 0.8);
  player.center_x = 100;
  player.setBottom(GROUND_LEVEL);
  platforms = new ArrayList<Sprite>();
  coins = new ArrayList<Sprite>();
  createPlatforms("map.csv");
  for (Sprite platform : platforms) {
  boolean hasBlockAbove = false;
  for (Sprite other : platforms) {
    if (other.center_x == platform.center_x &&
        Math.abs(other.center_y - (platform.center_y - SPRITE_SIZE)) < 2) {
      hasBlockAbove = true;
      break;
    }
  }
  boolean tooCloseToPlayer = dist(platform.center_x, platform.getTop(), player.center_x, player.getBottom()) < SPRITE_SIZE;
  if (!hasBlockAbove && !tooCloseToPlayer && Math.random() < 0.2) {
    Coin coin = new Coin(gold, SPRITE_SCALE);
    coin.center_x = platform.center_x;
    coin.setBottom(platform.getTop());
    coins.add(coin);
  }
}
  totalCoins = coins.size();
  numCoins = 0;
  isGameOver = false;

  enemy1 = new Enemy(bee, SPRITE_SCALE, 200, 400);
  enemy1.center_x = 200;
  enemy1.center_y = 350;
  enemy2 = new Enemy(bee, SPRITE_SCALE, 900, 1050);
  enemy2.center_x = 900;
  enemy2.center_y = 500;
}

void draw(){
  background(300);
  scroll();
  displayAll();
  if(!isGameOver){
    updateAll();
  }
}

void displayAll() {
  for (Sprite platform : platforms) platform.display();
  for (Sprite coin : coins) coin.display();
  player.display();
  enemy1.display();
  enemy2.display();

  fill(250);
  textSize(32);
  text("Coins: " + numCoins + "/" + totalCoins, view_x + 50, view_y + 50);
  for (int i = 0; i < 3; i++) {
  PImage heartImg;
  if (i < player.lives) {
    heartImg = heartFull;
  } else {
    heartImg = heartEmpty;
  }
  image(heartImg, view_x + 50 + i * 40, view_y + 100, 32, 32);
}

  if (isGameOver) {
    fill(0, 0, 255);
    text("GAME OVER!", view_x + width / 2 - 100, view_y + height / 2);
    text(player.lives == 0 ? "You lose!" : "You win!", view_x + width / 2 - 100, view_y + height / 2 + 50);
    text("Press SPACE to restart!", view_x + width / 2 - 100, view_y + height / 2 + 100);
  }
}

void updateAll(){
  player.update();
  player.updateAnimation();
  resolvePlatformCollisions(player, platforms);

  enemy1.update();
  enemy1.updateAnimation();
  enemy2.update();
  enemy2.updateAnimation();

  for (Sprite coin : coins) {
    if (coin instanceof AnimatedSprite) ((AnimatedSprite) coin).updateAnimation();
  }

  collectCoins();
  checkDeath();
}

void collectCoins(){
  ArrayList<Sprite> coin_list = checkCollisionList(player, coins);
  for(Sprite coin: coin_list){
    numCoins++;
    coins.remove(coin);
  }
  if(coins.size() == 0){
    isGameOver = true;
  }
}

void checkDeath(){
  boolean collideEnemy1 = checkCollision(player, enemy1);
  boolean collideEnemy2 = checkCollision(player, enemy2);
  boolean fallOffCliff = player.getBottom() > GROUND_LEVEL;
  if(collideEnemy1 || collideEnemy2 || fallOffCliff){
    player.lives--;
    if(player.lives == 0){
      isGameOver = true;
    } else {
      player.center_x = 100;
      player.setBottom(GROUND_LEVEL);
    }
  }
}

void keyPressed(){
  if(keyCode == RIGHT) player.change_x = MOVE_SPEED;
  else if(keyCode == LEFT) player.change_x = -MOVE_SPEED;
  else if(key == ' ' && isOnPlatforms(player, platforms)) player.change_y = -JUMP_SPEED;
  else if(isGameOver && key == ' ') setup();
}

void keyReleased(){
  if(keyCode == RIGHT || keyCode == LEFT) player.change_x = 0;
}

void scroll(){
  float left_boundary = view_x + LEFT_MARGIN;
  if (player.getLeft() < left_boundary) view_x -= (left_boundary - player.getLeft());

  float right_boundary = view_x + width - RIGHT_MARGIN;
  if (player.getRight() > right_boundary) view_x += (player.getRight() - right_boundary);

  float top_boundary = view_y + VERTICAL_MARGIN;
  if (player.getTop() < top_boundary) view_y -= (top_boundary - player.getTop());

  float bottom_boundary = view_y + height - VERTICAL_MARGIN;
  if (player.getBottom() > bottom_boundary) view_y += (player.getBottom() - bottom_boundary);

  translate(-view_x, -view_y);
}

public boolean isOnPlatforms(Sprite s, ArrayList<Sprite> walls){
  s.center_y += 5;
  boolean on = checkCollisionList(s, walls).size() > 0;
  s.center_y -= 5;
  return on;
}

public void resolvePlatformCollisions(Sprite s, ArrayList<Sprite> walls){
  s.change_y += GRAVITY;
  s.center_y += s.change_y;
  ArrayList<Sprite> col_list = checkCollisionList(s, walls);
  if(!col_list.isEmpty()){
    Sprite collided = col_list.get(0);
    if(s.change_y > 0) s.setBottom(collided.getTop());
    else s.setTop(collided.getBottom());
    s.change_y = 0;
  }
  s.center_x += s.change_x;
  col_list = checkCollisionList(s, walls);
  if(!col_list.isEmpty()){
    Sprite collided = col_list.get(0);
    if(s.change_x > 0) s.setRight(collided.getLeft());
    else s.setLeft(collided.getRight());
  }
}

boolean checkCollision(Sprite s1, Sprite s2){
  return !(s1.getRight() <= s2.getLeft() || s1.getLeft() >= s2.getRight() ||
           s1.getBottom() <= s2.getTop() || s1.getTop() >= s2.getBottom());
}

public ArrayList<Sprite> checkCollisionList(Sprite s, ArrayList<Sprite> list){
  ArrayList<Sprite> collision_list = new ArrayList<Sprite>();
  for(Sprite p: list){
    if(checkCollision(s, p)) collision_list.add(p);
  }
  return collision_list;
}
void createPlatforms(String filename){
  String[] lines = loadStrings(filename);
  for(int row = 0; row < lines.length; row++){
    String[] values = split(lines[row], ",");
    for(int col = 0; col < values.length; col++){
      if(values[col].equals("1")){
        Sprite s = new Sprite(red_brick, SPRITE_SCALE);
        s.center_x = SPRITE_SIZE/2 + col * SPRITE_SIZE;
        s.center_y = SPRITE_SIZE/2 + row * SPRITE_SIZE;
        platforms.add(s);
      }
      else if(values[col].equals("2")){
        Sprite s = new Sprite(snow, SPRITE_SCALE);
        s.center_x = SPRITE_SIZE/2 + col * SPRITE_SIZE;
        s.center_y = SPRITE_SIZE/2 + row * SPRITE_SIZE;
        platforms.add(s);
      }
      else if(values[col].equals("3")){
        Sprite s = new Sprite(brown_brick, SPRITE_SCALE);
        s.center_x = SPRITE_SIZE/2 + col * SPRITE_SIZE;
        s.center_y = SPRITE_SIZE/2 + row * SPRITE_SIZE;
        platforms.add(s);
      }
      else if(values[col].equals("4")){
        Sprite s = new Sprite(crate, SPRITE_SCALE);
        s.center_x = SPRITE_SIZE/2 + col * SPRITE_SIZE;
        s.center_y = SPRITE_SIZE/2 + row * SPRITE_SIZE;
        platforms.add(s);
      }
    }
  }
}
 
