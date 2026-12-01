#include <iostream>
#include <vector>
#include <string>
#include <fstream>
#include <algorithm>
#include <ctime>

// Description of how the maze will be displayed
class Cell {
public:
    bool visited;
    int row;
    int col;

    // Only need to manipulate 2 walls for each cell since cells share walls
    bool northWall;
    bool eastWall;

    // For A* algorithm
    bool open;
    bool closed;
    int hCost; // Heuristic (estimated) cost of moving from current cell to final cell
    int gCost;  // Cost of moving from initial cell to current cell
    int fCost; // gCost + hCost
    Cell* parent;
    bool path;
    bool search;

    Cell() : visited(false), row(0), col(0), northWall(true), eastWall(true), 
             open(false), closed(false), hCost(0), gCost(0), fCost(0), parent(nullptr), path(false), search(false) {}

    void setGcost(const int currentgCost) {
        gCost = currentgCost + 1;
    }

    void setHcost(const int startRow, const int startCol, const int targetRow, const int targetCol) {
        hCost = abs(targetRow - startRow) + abs(targetCol - startCol); // Manhattan distance
    }

    void setFcost() {
        fCost = gCost + hCost;
    }
};

class Maze {
private:
    // Number of cells described with width and height
    int height;
    int width;

    // 2D maze vector
    std::vector<std::vector<Cell>> maze;

    // Create vector of strings to store directions of solution
    std::vector<std::string> solution;

public:
    // Constructor and methods
    Maze(const int inputHeight = 10, const int inputWidth = 10)
        : height{ inputHeight }, width{ inputWidth } {
        std::cout << "Dimensions have been initialized\n";
    }
    void displayMazeDimensions() const {
        std::cout << "The width of the maze is " << width << std::endl;
        std::cout << "The height of the maze is " << height << std::endl;
    }
    void initialiseMaze();
    void displayMaze() const;
    void generateMaze();
    void solveMaze();
    void saveSolutionToTxtFile();
};

void Maze::initialiseMaze() {
    for (int i = 0; i < height; i++) {
        std::vector<Cell> mazeRow;
        for (int j = 0; j < width; j++) {
            Cell cell;
            cell.row = i;
            cell.col = j;
            mazeRow.push_back(cell);
        }
        maze.push_back(mazeRow);
    }
    std::cout << "Maze has been initialized\n";
}

void Maze::displayMaze() const {
    // Code for displaying maze
    for (auto const& mazeRow : maze) {
        // Print top/bottom walls
        for (auto const& cell : mazeRow) {
            std::cout << "+";
            // Print if top wall is true
            if (cell.northWall) {
                std::cout << "---";
            } else {
                std::cout << "   ";
            }
        }
        std::cout << "+" << std::endl;

        // Print left/right walls on next line
        std::cout << "|";
        for (auto const& cell : mazeRow) {
            // Print if right wall is true ( x = path, o = searched node but not part of path)
            if (cell.eastWall && cell.path && !cell.search) {
                std::cout << " x |";
            } else if (cell.eastWall && !cell.path && !cell.search) {
                std::cout << "   |";
            } else if (!cell.eastWall && cell.path && !cell.search) {
                std::cout << " x  ";
            } else if (cell.eastWall && cell.path && cell.search) {
                std::cout << " x |";
            } else if (cell.eastWall && !cell.path && cell.search) {
                std::cout << " o |";
            } else if (!cell.eastWall && !cell.path && cell.search) {
                std::cout << " o  ";
            } else if (!cell.eastWall && cell.path && cell.search) {
                std::cout << " x  ";
            } else {
                std::cout << "    "; // 000
            }
        }
        std::cout << std::endl;
    }

    // Print final bottom walls
    for (int i = 0; i < width; i++) {
        std::cout << "+---";
    }
    std::cout << "+" << std::endl;
}

void Maze::generateMaze() {
    // Code for generating maze
    srand(time(0));

    std::vector<std::pair<unsigned char, unsigned char>> mazeStack;
    std::vector<std::pair<unsigned char, unsigned char>> neighbours;

    unsigned char row = 0;
    unsigned char col = 0;

    maze[row][col].visited = true;
    mazeStack.push_back(std::make_pair(row, col));

    while (!mazeStack.empty()) {
        row = mazeStack.back().first;
        col = mazeStack.back().second;
        mazeStack.pop_back();

        if (row > 0 && !maze[row - 1][col].visited) {
            neighbours.push_back(std::make_pair(row - 1, col));
        }
        if (col < width - 1 && !maze[row][col + 1].visited) {
            neighbours.push_back(std::make_pair(row, col + 1));
        }
        if (row < height - 1 && !maze[row + 1][col].visited) {
            neighbours.push_back(std::make_pair(row + 1, col));
        }
        if (col > 0 && !maze[row][col - 1].visited) {
            neighbours.push_back(std::make_pair(row, col - 1));
        }

        if (!neighbours.empty()) {
            mazeStack.push_back(std::make_pair(row, col));
            int randomIndex = rand() % neighbours.size();
            std::pair<int, int> randomNeighbour = neighbours[randomIndex];
            maze[randomNeighbour.first][randomNeighbour.second].visited = true;
            mazeStack.push_back(randomNeighbour);

            if (randomNeighbour.first == row - 1) {
                maze[row][col].northWall = false;
            } else if (randomNeighbour.second == col + 1) {
                maze[row][col].eastWall = false;
            } else if (randomNeighbour.first == row + 1) {
                maze[randomNeighbour.first][randomNeighbour.second].northWall = false;
            } else {
                maze[randomNeighbour.first][randomNeighbour.second].eastWall = false;
            }
            neighbours.clear();
        }
    }
    std::cout << "Maze has been generated!\n";
}

void Maze::solveMaze() {
    // Set of nodes to be evaluated
    std::vector<Cell*> openList;

    // Set of nodes already evaluated
    std::vector<Cell*> closedList;

    // Set target node
    int targetRow = height - 1;
    int targetCol = width - 1;
    Cell* targetNode = &maze[targetRow][targetCol];

    // Set start and current node
    int startRow = 0;
    int startCol = 0;
    Cell* startNode = &maze[startRow][startCol];
    Cell* currentNode = startNode;

    // Print out start and end coordinates
    std::cout << "\nStart coordinates are: " << startRow << ", " << startCol << std::endl;
    std::cout << "Target coordinates are: " << targetRow << ", " << targetCol << std::endl;

    // Add current node to open list
    openList.push_back(currentNode);
    currentNode->open = true;

    // Initialize neighbouring cell pointers to nullptr
    Cell* neighbourNode{ nullptr };

    // Set some variables
    int currentLowestfCost = 0;
    int currentLowestfCostIndex = 0;

    // Loop
    while (1) {
        // Set current node to node with lowest fCost in open list
        currentLowestfCost = openList[0]->fCost;
        currentLowestfCostIndex = 0;
        for (unsigned int i = 1; i < openList.size(); i++) {
            if (openList[i]->fCost < currentLowestfCost) {
                currentLowestfCost = openList[i]->fCost;
                currentLowestfCostIndex = i;
            }
        }
        currentNode = openList[currentLowestfCostIndex];

        // Remove current node from open list
        openList.erase(openList.begin() + currentLowestfCostIndex);
        currentNode->open = false;

        // Add current node to closed list
        closedList.push_back(currentNode);
        currentNode->closed = true;

        // Escape loop if current node is equal to target node
        if (currentNode == targetNode) {
            break;
        }

        // For each neighbour (4 adjacent) of the current [row][col]
        for (int j = -1; j < 2; j++) {
            for (int i = -1; i < 2; i++) {
                // Skip if diagonal neighbour or current node
                if (i == j || i == -j || (i == 0 && j == 0)) {
                    continue;
                }
                // Skip if neighbour is out of bounds
                if (currentNode->row + i < 0 || currentNode->col + j < 0 || currentNode->row + i >= height || currentNode->col + j >= width) {
                    continue;
                }
                // Skip if neighbour is in closed list
                if (maze[currentNode->row + i][currentNode->col + j].closed) {
                    continue;
                }
                // Skip if current neighbour is north and north wall exists
                if (i == -1 && j == 0 && maze[currentNode->row][currentNode->col].northWall) {
                    continue;
                }
                // Skip if current neighbour is east and east wall exists
                if (i == 0 && j == 1 && maze[currentNode->row][currentNode->col].eastWall) {
                    continue;
                }
                // Skip if current neighbour is south and south wall exists
                if (i == 1 && j == 0 && maze[currentNode->row + 1][currentNode->col].northWall) {
                    continue;
                }
                // Skip if current neighbour is west and west wall exists
                if (i == 0 && j == -1 && maze[currentNode->row][currentNode->col - 1].eastWall) {
                    continue;
                }

                // Set gCost of neighbour
                neighbourNode = &maze[currentNode->row + i][currentNode->col + j];
                neighbourNode->setGcost(currentNode->gCost);

                // If new path to neighbour is shorter or neighbour is not in open list
                if (neighbourNode->gCost < currentNode->gCost || !neighbourNode->open) {
                    // Set fCost of neighbour
                    neighbourNode->setHcost(startRow, startCol, targetRow, targetCol);
                    neighbourNode->setFcost();
                    // Set parent of neighbour to current
                    neighbourNode->parent = currentNode;
                    neighbourNode->search = true;
                    // If neighbour is not in open list
                    if (!neighbourNode->open) {
                        neighbourNode->open = true;
                        openList.push_back(neighbourNode);
                    }
                }
            }
        }
    }

    // Maze has been solved
    // Now backtrack from target node to find path and store solution
    int deltaRow = 0;
    int deltaCol = 0;
    currentNode = targetNode;
    while (currentNode != startNode) {
        deltaRow = currentNode->parent->row - currentNode->row;
        deltaCol = currentNode->parent->col - currentNode->col;

        // If backtracking to north node
        if (deltaRow == -1 && deltaCol == 0) {
            solution.push_back("South");
        }
        // Else if backtracking to east node
        else if (deltaRow == 0 && deltaCol == 1) {
            solution.push_back("West");
        }
        // Else if backtracking to south node
        else if (deltaRow == 1 && deltaCol == 0) {
            solution.push_back("North");
        }
        // Else must be backtracking to west node
        else {
            solution.push_back("East");
        }

        currentNode->path = true;
        currentNode = currentNode->parent;
    }
    startNode->path = true;
    std::reverse(solution.begin(), solution.end());
    std::cout << "Maze has been solved!\n";
    std::cout << "x = path, o = search area\n";
}

void Maze::saveSolutionToTxtFile() {
    std::ofstream solutionFile("Maze_Solution.txt");
    if (solutionFile.is_open()) {
        solutionFile << "The solution to the maze is: \n";
        for (int i = 0; i < solution.size(); i++) {
            solutionFile << solution[i] << std::endl;
        }
        solutionFile.close();
    } else {
        std::cout << "Unable to open file.\n";
    }
}

int main() {
    // Define dimensions
    int height;
    int width;
    std::cout << "Unesite height:";
    std::cin >> height;
    std::cout << "Unesite width:";
    std::cin >> width;

    // Create maze object
    Maze maze(height, width);
    // Display maze dimensions and initialize maze
    maze.displayMazeDimensions();
    maze.initialiseMaze();

    // Generate maze (using depth-first search with backtracker algorithm) and display it
    maze.generateMaze();
    maze.displayMaze();

    // Solve maze (using A* algorithm) and display it
    maze.solveMaze();
    maze.displayMaze();

    // Save solution to a txt file
    maze.saveSolutionToTxtFile();

    return 0;
}

