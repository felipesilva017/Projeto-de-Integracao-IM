import processing.serial.*;

Serial myPort;
int potValue = 0;

float ballX, ballY;
float ballSpeedX;
float ballSpeedY;

float playerX;
float playerY;

float enemyX, enemyY;

float paddleW = 80;
float paddleH = 15;

boolean gameStarted = false;
boolean gameOver = false;
boolean playerWon = false;

float maxSpeed = 6;

void setup() {
  size(600, 400);
  playerY = height - 30;

  myPort = new Serial(this, "COM25", 9600);

  resetGame();
}

void draw() {
  background(0);

  readSerial();

  if (!gameStarted) {
    drawStartScreen();
  } else if (gameOver) {
    drawEndScreen();
  } else {
    runGame();
  }
}

void readSerial() {
  while (myPort.available() > 0) {
    String data = myPort.readStringUntil('\n');
    if (data != null) {
      potValue = int(trim(data));
    }
  }
}

void runGame() {
  // Bola
  fill(255);
  ellipse(ballX, ballY, 15, 15);

  ballX += ballSpeedX;
  ballY += ballSpeedY;

  if (ballX < 0 || ballX > width) {
    ballSpeedX *= -1;
  }

  // controle pelo potenciômetro
  playerX = map(potValue, 0, 1023, paddleW/2, width - paddleW/2);

  rectMode(CENTER);
  fill(0, 0, 255);
  rect(playerX, playerY, paddleW, paddleH);

  // IA
  float predictedX = ballX + ballSpeedX * 4;
  predictedX = constrain(predictedX, paddleW/2, width - paddleW/2);

  float error = map(abs(ballSpeedY), 0, maxSpeed, 15, 60);
  enemyX = lerp(enemyX, predictedX + random(-error, error), 0.05);
  enemyY = 30;

  fill(255, 0, 0);
  rect(enemyX, enemyY, paddleW, paddleH);

  // Colisão jogador
  if (ballY > playerY - paddleH/2 &&
      ballY < playerY + paddleH/2 &&
      ballX > playerX - paddleW/2 &&
      ballX < playerX + paddleW/2) {

    float offset = (ballX - playerX) / (paddleW/2);
    ballSpeedX = offset * 4;

    ballSpeedY = -abs(ballSpeedY);
    ballSpeedY *= 1.03;
    ballSpeedY = constrain(ballSpeedY, -maxSpeed, maxSpeed);

    ballY = playerY - paddleH;
  }

  // Colisão inimigo
  if (ballY > enemyY - paddleH/2 &&
      ballY < enemyY + paddleH/2 &&
      ballX > enemyX - paddleW/2 &&
      ballX < enemyX + paddleW/2) {

    float offset = (ballX - enemyX) / (paddleW/2);
    ballSpeedX = offset * 3;

    ballSpeedY = abs(ballSpeedY);
    ballSpeedY *= 1.01;
    ballSpeedY = constrain(ballSpeedY, -maxSpeed, maxSpeed);

    ballY = enemyY + paddleH;
  }

  // Vitória
  if (ballY < 0) {
    playerWon = true;
    gameOver = true;
    myPort.write('W'); // acende LED vitória
  }

  // Derrota
  if (ballY > height) {
    playerWon = false;
    gameOver = true;
    myPort.write('L'); // acende LED derrota
  }
}

void drawStartScreen() {
  fill(255);
  textAlign(CENTER);
  textSize(30);
  text("PONG", width/2, height/2 - 40);

  rectMode(CENTER);
  fill(100, 200, 100);
  rect(width/2, height/2 + 20, 150, 50);

  fill(0);
  textSize(20);
  text("START", width/2, height/2 + 28);
}

void drawEndScreen() {
  textAlign(CENTER);
  textSize(28);

  if (playerWon) {
    fill(0, 255, 0);
    text("VOCÊ GANHOU!", width/2, height/2 - 20);
  } else {
    fill(255, 0, 0);
    text("GAME OVER", width/2, height/2 - 20);
  }

  fill(255);
  textSize(18);
  text("Clique para reiniciar", width/2, height/2 + 20);
}

void mousePressed() {
  if (!gameStarted) {
    gameStarted = true;
    myPort.write('R'); // reset LEDs
  } else if (gameOver) {
    resetGame();
    gameStarted = true;
    myPort.write('R');
  }
}

void resetGame() {
  ballX = width/2;
  ballY = height/2;

  ballSpeedX = random(-2, 2);
  ballSpeedY = random(2, 3);

  enemyX = width/2;

  gameOver = false;
  playerWon = false;
}
