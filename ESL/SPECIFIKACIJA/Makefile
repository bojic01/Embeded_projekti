CXX = g++
TARGET = specifikacija
SRC = specifikacija.cpp

all: $(TARGET)

$(TARGET): $(SRC)
	$(CXX) -o $(TARGET) $(SRC)

profile: $(TARGET)
	valgrind --tool=callgrind --callgrind-out-file=callgrind.out ./$(TARGET)

visualize: profile
	kcachegrind callgrind.out

clean:
	rm -f $(TARGET) callgrind.out.*
