int potPin = A0;

int ledWin = 6;
int ledLose = 3;

int lastValue = -1;

void setup() {
  Serial.begin(9600);

  pinMode(ledWin, OUTPUT);
  pinMode(ledLose, OUTPUT);
}


void loop() {
  int potValue = analogRead(potPin);

  if (abs(potValue - lastValue) > 2) { // tolerância
    Serial.println(potValue);
    lastValue = potValue;
  }

  if (Serial.available() > 0) {
    char command = Serial.read();

    if (command == 'W') {
      digitalWrite(ledWin, HIGH);
      digitalWrite(ledLose, LOW);
    } 
    else if (command == 'L') {
      digitalWrite(ledWin, LOW);
      digitalWrite(ledLose, HIGH);
    } 
    else if (command == 'R') {
      digitalWrite(ledWin, LOW);
      digitalWrite(ledLose, LOW);
    }
  }

  delay(50);
}