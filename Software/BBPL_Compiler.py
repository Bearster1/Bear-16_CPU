import shlex  # noqa: N999

# This is the BBPL compiler.

# I am making this due to the difficulty of creating a much more advanced programming language like Bear.
# BBPL stands for Basic Bear Programming Language
# This has a few main features:
#   if statements
#   for loops
#   while loops
#   subroutines with parameters
#   larger expressions (for example r0 = r5 + $0010)
#   variables
#   arrays (Currently you cannot use this in logic expressions. You also can't address using " ")
# This will still use the basic assembly registers as variables but it will have additional features such as if statements, for loops, while loops.
# The indicator for a special line is brackets ()
# Multi-line statements (if, for, while, subroutines) must have the name before the bracket, this is for everything included in them.
#
# One huge rule of this is DONT USE THE ACC AS A STORAGE. IT WILL GET OVERWRITTEN VERY QUICKLY
#
# Adding variables.
# These must be defined before being used. To define a variable do: '   var {name}({expression})'
# Afterwards anything with the same name will become the address correlating to the data of that variable.
# Each variable holds 2 bytes of data. This is always an int.
# The variable will be initilised with the data inside the brackets.

variables = []
variableStart = 0x0500
variableEnd = 0x0600

arrayStart = 0x1000
arrayEnd = 0x2000

arrayNext = arrayStart

labelCounter = 0

def makeHex(number: int) -> str:
    return "$" + hex( number & 0xFFFF).replace('0x', '').zfill(4)

def base(number: str) -> int:
    number = number.strip()
    if number[0] == "$":
        # Hex

        number = number[1:]
        value = int(number, 16)
    elif number[0] == "%":
        # Bin
        
        number = number[1:]
        value = int(number, 2)
    elif number[0] == "£":
        # Oct

        number = number[1:]
        value = int(number, 8)
    else:
        # Den
        value = int(number)
    return value

def getFile() -> str:
    while True:
        fileName = input("Enter the BBPL program you would like to compile (with the extension): ")
        if fileName[-5:] != ".bbpl":
            print("The filename must have a .bbpl extension.")
            continue
        try:
            with open(f"Bear-16_CPU/Software/BBPL/{fileName}", "r"):
                return fileName
        except FileNotFoundError:
            print("This file does not exist")
            continue

def writeFile(fileName: str, assembly: list[str]) -> None:
    fileName = fileName[:-5] + ".asm"
    with open(f"Bear-16_CPU/Software/Assembly/{fileName}", "w") as file:
        for i in range(len(assembly)):
            line = assembly[i]
            if i != len(assembly) - 1:
                line += "\n"
            file.write(line)

def decode(fileName: str) -> list[str]:
    assembly = []
    code = []
    with open(f"Bear-16_CPU/Software/BBPL/{fileName}", "r") as file:
        for line in file:
            code.append(line.replace('\n', ''))
        code = loadIncludes(code)

        for line in code:
            specialLine = False
            line = line.replace('\n', '')
            if ";" in line or "(" in line:
                quote1 = False
                quote2 = False
                for indexJ in range(len(line)):
                    character = line[indexJ]
                    if character == "'":
                        quote1 = not quote1
                    elif quote1:
                        continue
                    if character == '"':
                        quote2 = not quote2
                    elif quote2:
                        continue            
                    if character == ";":
                        line = line[:indexJ]
                        break
                    elif character == "(":
                        specialLine = True
                        continue
            if line.strip() == "":
                continue

            if specialLine:
                decodedAssembly = decodeSpecial(line)
                if decodedAssembly[0] == "FAIL":
                    print("An error occurred when decoding special")
                    return ["FAIL"]
                for line in decodedAssembly:
                    assembly.append(line)  # noqa: PERF402 
            else:
                assembly.append(line)
    return assembly

tokens = ["+", "-", "^", "|", "&", "<<", ">>", "_", "~", "ADDC", "SUBC"] # _ is for negate    
    
def decodeSpecial(line: str) -> list[str]:
    decodedAssembly = []

    tokenInLine = False
    for token in tokens:
        if token in line:
            tokenInLine = True
            break
    name = line.split(maxsplit=1)[1].split('(', maxsplit=1)[0]
    instruction = line.strip().split(maxsplit=1)[0]

    if "for" == instruction[:3] or "for" == instruction[3:6]:
        # For loop
        if "end" in instruction:
            # for loop end
            decodedAssembly.append(f"    JMP {name}")
            decodedAssembly.append(f"{name}end:")
        else:
            # for loop start
            equationSide = line.split("(", maxsplit=1)[1].strip()[:-2]
            equationSide = shlex.split(equationSide, posix=False)

            expressionAssembly = expression(equationSide)
            for codeLine in expressionAssembly:
                decodedAssembly.append(codeLine)  # noqa: PERF402
    
            decodedAssembly.append("    PUSH acc")
            decodedAssembly.append(f"{name}:")
            decodedAssembly.append("    POP acc")
            decodedAssembly.append(f"    JEQ acc {name}end")
            decodedAssembly.append("    SUB 1")
            decodedAssembly.append("    PUSH acc")

    elif "while" == instruction[:5] or "while" == instruction[3:8]:
        # While loop
        if "end" in instruction:
            decodedAssembly.append(f"    JMP {name}")
            decodedAssembly.append(f"{name}end:")
        else:
            decodedAssembly.append(f"{name}:")

            equationSide = line.split("(", maxsplit=1)[1].strip()[:-2]
            equationSide = shlex.split(equationSide, posix=False)

            expressionAssembly = logicExpression(equationSide, name)
            if expressionAssembly[0] == "FAIL": 
                print("You must only have one symbol per section of a logic expression (sections are split by combination symbols)")
                return ["FAIL"]
            for codeLine in expressionAssembly:
                decodedAssembly.append(codeLine)  # noqa: PERF402

    elif "if" == instruction[:2] or "if" == instruction[3:5]:
        # If statement
        if "end" in instruction:
            decodedAssembly.append(f"{name}end:")
        else:
            decodedAssembly.append(f"{name}:")

            equationSide = line.split("(", maxsplit=1)[1].strip()[:-2]
            equationSide = shlex.split(equationSide, posix=False)

            expressionAssembly = logicExpression(equationSide, name)
            if expressionAssembly[0] == "FAIL": 
                print("You must only have one symbol per section of a logic expression (sections are split by combination symbols)")
                return ["FAIL"]
            for codeLine in expressionAssembly:
                decodedAssembly.append(codeLine)  # noqa: PERF402

    elif "function" == instruction:
        # Function
        decodedAssembly.append(f"{name}:")
        decodedAssembly.append("    POP r0")
        reverse_parameters = line.split("(", maxsplit=1)[1].replace(' ', '')[:-2].split(',')
        parameters = []
        for i in range(len(reverse_parameters)-1, -1, -1):
            parameters.append(reverse_parameters[i])
        
        for parameter in parameters:
            if parameter == "":
                continue

            if parameter in variables:
                address = "$" + hex((variables.index(parameter) + variableStart) & 0xFFFF).replace('0x', '').zfill(4)
                decodedAssembly.append("    POP acc")
                decodedAssembly.append(f"    STM acc {address}")
            else:
                decodedAssembly.append(f"    POP {parameter}")
        decodedAssembly.append("    PUSH r0")

    elif "return" == instruction:
        # Return
        decodedAssembly.append("    POP r0")
        unsplit_returnVals = line.split("(", maxsplit=1)[1].strip()[:-1]

        returnVals = letterSplit(unsplit_returnVals, ",")

        for returnVal in returnVals:
            if returnVal == "":
                continue
            equationSide = shlex.split(returnVal, posix=False)

            expressionAssembly = expression(equationSide)
            for codeLine in expressionAssembly:
                decodedAssembly.append(codeLine)  # noqa: PERF402

            decodedAssembly.append("    PUSH acc")
        decodedAssembly.append("    PUSH r0")
        decodedAssembly.append("    RSR")

    elif "call" == instruction:
        # calling a function
        unsplit_parameters = line.split("(", maxsplit=1)[1].strip()[:-1]

        parameters = letterSplit(unsplit_parameters, ",")
                
        for parameter in parameters:
            if parameter == "":
                continue
            equationSide = shlex.split(parameter.strip(), posix=False)

            expressionAssembly = expression(equationSide)
            for codeLine in expressionAssembly:
                decodedAssembly.append(codeLine)  # noqa: PERF402

            decodedAssembly.append("    PUSH acc")
        decodedAssembly.append(f"    JSR {name}")

    elif "var" == instruction:
        address = ( len(variables) + variableStart) & 0xFFFF
        if address >= variableEnd:
            print(f"You must have less than {variableEnd - variableStart} variable", end="")
            if variableEnd - variableStart == 1: print(".")
            else: print("s.")

            return ["FAIL"]
        address = "$" + hex(( len(variables) + variableStart) & 0xFFFF).replace('0x', '').zfill(4)

        equationSide = line.split("(", maxsplit=1)[1].strip()[:-1]
        equationSide = shlex.split(equationSide, posix=False)

        expressionAssembly = expression(equationSide)
        for codeLine in expressionAssembly:
            decodedAssembly.append(codeLine)  # noqa: PERF402

        
        decodedAssembly.append(f"    STM acc {address}")

        variables.append(name)

    elif "arr" == instruction:
            address = ( len(variables) + variableStart) & 0xFFFF
            if address >= variableEnd:
                print(f"You must have less than {variableEnd - variableStart} variable", end="")
                if variableEnd - variableStart == 1: print(".")
                else: print("s.")
    
                return ["FAIL"]
            address = "$" + hex(( len(variables) + variableStart) & 0xFFFF).replace('0x', '').zfill(4)
    
            equationSide = line.split("(", maxsplit=1)[1].strip()[:-1]
            equationSide = shlex.split(equationSide, posix=False)
    
            size = base(equationSide[0])

            global arrayNext
            decodedAssembly.append(f"    LDR acc {makeHex(size)}")
            decodedAssembly.append(f"    STM acc {makeHex(arrayNext)}")

            decodedAssembly.append(f"    LDR acc {makeHex(arrayNext + 1)}")
            decodedAssembly.append(f"    STM acc {address}")
    
            variables.append(name)

            arrayNext += size

            if arrayNext >= arrayEnd:
                print(f"You must have less than {arrayEnd - arrayStart} elements in an array.", end="")
                return ["FAIL"]

    else:
        # Calculation

        # this will go left to right
        sides = line.split("=", maxsplit=1)
        sides[1] = sides[1].strip()[1:-1]
        sides[0] = sides[0].strip()

        equationSide = shlex.split(sides[1], posix=False)

        expressionAssembly = expression(equationSide)
        for codeLine in expressionAssembly:
            decodedAssembly.append(codeLine)

        if "[" in sides[0]:
            parts = sides[0][:-1].split('[', maxsplit=1)
            name = parts[0]
            decodedAssembly.append("    PUSH r0")
            decodedAssembly.append("    PUSH acc")

            address = "$" + hex((variables.index(name) + variableStart) & 0xFFFF).replace('0x', '').zfill(4)
            decodedAssembly.append(f"    LDM acc {address}") # This holds the address of the start of the array
            decodedAssembly.append("    PUSH acc") # push acc to decode expression of array

            equationPart = shlex.split(parts[1], posix=False)

            equationAssembly = expression(equationPart)
            for codeLine in equationAssembly:
                decodedAssembly.append(codeLine)

            # acc now contains the index to get
            decodedAssembly.append("    POP r0")
            decodedAssembly.append("    ADD r0")
            # acc now contains the address of the index
            decodedAssembly.append("    POP r0")
            # r0 now contains the data
            decodedAssembly.append("    STM r0 acc")


            decodedAssembly.append("    POP r0")
        elif sides[0] in variables:
            address = "$" + hex((variables.index(sides[0]) + variableStart) & 0xFFFF).replace('0x', '').zfill(4)
            decodedAssembly.append(f"    STM acc {address}")
        else:
            decodedAssembly.append(f"    LDR {sides[0]} acc")

    return decodedAssembly

# These are restricted. Main rules are NO bitwise operators
def logicExpression(equationSide: list[str], name: str) -> list[str]:
    logicSymbols = [">", "=", ">=", "<", "<=", "!="]
    logicSymbolInvertDict = {">": "<=", "=": "!=", ">=": "<", "<": ">=", "<=": ">", "!=": "="}
    combinationSymbols = ["and", "or", "not"]

    sym = "-"
    numSyms = 0
    for i in equationSide:
        if i in logicSymbols:
            numSyms += 1
        elif i in combinationSymbols:
            numSyms = 0
        if numSyms > 1:
            return ["FAIL"]

    i = 0
    while i <= len(equationSide):
        tok = equationSide[i]
        if tok in logicSymbols:

            if i + 1 >= len(equationSide):
                equationSide.append("0")
                break
            elif equationSide[i + 1] in combinationSymbols:
                equationSide.insert(i + 1, "0")
            else:
                if equationSide[i + 1] in tokens:
                    equationSide[i] = tok
                    match equationSide[i + 1]:
                        case "-": sym = "+"
                        case _: sym = "-"
                    del equationSide[i + 1]
                    i -= 1
                else:
                    equationSide.insert(i + 2, tok)
                    equationSide[i] = sym
                    sym = "-"
        i += 1
    i = 0
    while i < len(equationSide):
        tok = equationSide[i]
        if tok == "not":
            del equationSide[i]
            while tok not in logicSymbols:
                tok = equationSide[i]
                i += 1
            equationSide[i - 1] = logicSymbolInvertDict[tok]
        i += 1

    decodedAssembly = []
    equation = []
    i = 0
    combination = "or"
    while i < len(equationSide):
        if i + 2 < len(equationSide):  # noqa: SIM102
            if equationSide[i + 2] in combinationSymbols:
                combination = equationSide[i + 2]
            
        tok = equationSide[i]
        if tok not in logicSymbols:
            if tok not in combinationSymbols:
                equation.append(tok)
        else:
            expressionAssembly = expression(equation)
            equation = []
            for codeLine in expressionAssembly:
                decodedAssembly.append(codeLine)

            if combination == "and":
                match tok:
                    case ">": decodedAssembly.append(f"    JLE acc {name}end")
                    case "=": decodedAssembly.append(f"    JNE acc {name}end")
                    case ">=": decodedAssembly.append(f"    JLT acc {name}end")
                    case "<": decodedAssembly.append(f"    JGE acc {name}end")
                    case "<=": decodedAssembly.append(f"    JGT acc {name}end")
                    case "!=": decodedAssembly.append(f"    JEQ acc {name}end")
            elif combination == "or":
                match tok:
                    case ">": decodedAssembly.append(f"    JGT acc {name}true")
                    case "=": decodedAssembly.append(f"    JEQ acc {name}true")
                    case ">=": decodedAssembly.append(f"    JGE acc {name}true")
                    case "<": decodedAssembly.append(f"    JLT acc {name}true")
                    case "<=": decodedAssembly.append(f"    JLE acc {name}true")
                    case "!=": decodedAssembly.append(f"    JNE acc {name}true")

            if i + 2 >= len(equationSide):
                if combination == "and": decodedAssembly.append(f"    JMP {name}true")
                elif combination == "or": decodedAssembly.append(f"    JMP {name}end")
            i += 1

        i += 1
        if i >= len(equationSide):
            decodedAssembly.append(f"{name}true:")

    return decodedAssembly

def expression(equationSide: list[str]) -> list[str]:
    brackets = False

    for i in range(len(equationSide)):
        val = equationSide[i]
        if val == "(" or val == ")":
            brackets = True


    decodedAssembly = []

    if brackets:
        # This requires a tree expression

        # TREE EXPRESSIONS WILL DO THE BRACKETS RIGHT TO LEFT. 10 - 5 & 3 will do the 5 & 3 first then do 10 - that.
        decodedAssembly = treeExpression(equationSide)
        return decodedAssembly

    if equationSide[0] in variables:
        address = "$" + hex((variables.index(equationSide[0]) + variableStart) & 0xFFFF).replace('0x', '').zfill(4)
        decodedAssembly.append(f"    LDM acc {address}")
    elif equationSide[0].split("[")[0] in variables:
        arrayParts = equationSide[0][:-1].split("[", maxsplit=1)
        decodedAssembly.append("    PUSH r0")
        if arrayParts[1] in variables:
            address = "$" + hex((variables.index(arrayParts[1]) + variableStart) & 0xFFFF).replace('0x', '').zfill(4)
            decodedAssembly.append(f"    LDM r0 {address}")
        else:
            decodedAssembly.append(f"    LDR r0 {arrayParts[1]}")
                    
        arrayAddress = "$" + hex((variables.index(arrayParts[0]) + variableStart) & 0xFFFF).replace('0x', '').zfill(4)
        decodedAssembly.append(f"    LDM acc {arrayAddress}")
        decodedAssembly.append("    ADD r0")

        decodedAssembly.append("    LDM acc acc")
        decodedAssembly.append("    POP r0")
    else:
        decodedAssembly.append("    LDR acc " + equationSide[0])
    equationSide = equationSide[1:]
    lastVal = None
    getNextVal = False
    for val in equationSide:
        if getNextVal:
            popR0 = False
            if val in variables:
                address = "$" + hex((variables.index(val) + variableStart) & 0xFFFF).replace('0x', '').zfill(4)
                decodedAssembly.append("    PUSH r0")
                decodedAssembly.append(f"    LDM r0 {address}")
                val = "r0"
                popR0 = True
            elif val.split("[")[0] in variables:
                arrayParts = val[:-1].split("[", maxsplit=1)
                decodedAssembly.append("    PUSH r0")
                if arrayParts[1] in variables:
                    address = "$" + hex((variables.index(arrayParts[1]) + variableStart) & 0xFFFF).replace('0x', '').zfill(4)
                    decodedAssembly.append(f"    LDM r0 {address}")
                else:
                    decodedAssembly.append(f"    LDR r0 {arrayParts[1]}")
                    
                arrayAddress = "$" + hex((variables.index(arrayParts[0]) + variableStart) & 0xFFFF).replace('0x', '').zfill(4)
                decodedAssembly.append("    PUSH acc")
                decodedAssembly.append(f"    LDM acc {arrayAddress}")
                decodedAssembly.append("    ADD r0")

                decodedAssembly.append("    LDM r0 acc")
                decodedAssembly.append("    POP acc")

                val = "r0"
                popR0 = True

            match lastVal:
                case "+": decodedAssembly.append("    ADD " + val)
                case "-": decodedAssembly.append("    SUB " + val)
                case "^": decodedAssembly.append("    XOR " + val)
                case "|": decodedAssembly.append("    OR " + val)
                case "&": decodedAssembly.append("    AND " + val)
                case "<<": decodedAssembly.append("    LTS " + val)
                case ">>": decodedAssembly.append("    RTS " + val)
                case "_": decodedAssembly.append("    NEG")
                case "~": decodedAssembly.append("    NOT")

                case "ADDC": decodedAssembly.append("    ADDC " + val)
                case "SUBC": decodedAssembly.append("    SUBC " + val)
            getNextVal = False

            if popR0:
                decodedAssembly.append("    POP r0")
    
        if val in tokens:
            getNextVal = True
        lastVal = val

    return decodedAssembly

def treeExpression(equationSide: list[str]) -> list[str]:
    equationSide.insert(0, "(")
    equationSide.append(")")
    decodedAssembly = []
    storedEquations = []

    decodedAssembly.append("    PUSH r0")
    for val in equationSide:
        if val == "(":
            # Unsure
            storedEquations.append("|")
        elif val == ")":
            equation = storedEquations.pop()
            while equation != "|":
                decodedAssembly.append("    POP r0")
                decodedAssembly.append("    POP acc")
                match equation:
                    case "+": decodedAssembly.append("    ADD r0")
                    case "-": decodedAssembly.append("    SUB r0")
                    case "^": decodedAssembly.append("    XOR r0")
                    case "|": decodedAssembly.append("    OR r0")
                    case "&": decodedAssembly.append("    AND r0")
                    case "<<": decodedAssembly.append("    LTS r0")
                    case ">>": decodedAssembly.append("    RTS r0")
                    case "_": decodedAssembly.append("    NEG")
                    case "~": decodedAssembly.append("    NOT")

                    case "ADDC": decodedAssembly.append("    ADDC r0")
                    case "SUBC": decodedAssembly.append("    SUBC r0")
                decodedAssembly.append("    PUSH acc")

                equation = storedEquations.pop()
        elif val in variables:
            address = "$" + hex((variables.index(val) + variableStart) & 0xFFFF).replace('0x', '').zfill(4)
            decodedAssembly.append(f"    LDM r0 {address}")
            decodedAssembly.append("    PUSH r0")
        elif val.split("[")[0] in variables:
            arrayParts = val[:-1].split("[", maxsplit=1)
            if arrayParts[1] in variables:
                address = "$" + hex((variables.index(arrayParts[1]) + variableStart) & 0xFFFF).replace('0x', '').zfill(4)
                decodedAssembly.append(f"    LDM r0 {address}")
            else:
                decodedAssembly.append(f"    LDR r0 {arrayParts[1]}")
                    
            arrayAddress = "$" + hex((variables.index(arrayParts[0]) + variableStart) & 0xFFFF).replace('0x', '').zfill(4)
            decodedAssembly.append("    PUSH acc")
            decodedAssembly.append(f"    LDM acc {arrayAddress}")
            decodedAssembly.append("    ADD r0")

            decodedAssembly.append("    LDM r0 acc")
            decodedAssembly.append("    POP acc")
            decodedAssembly.append("    PUSH r0")
        elif val in tokens:
            # This is a equation
            storedEquations.append(val)
        else:
            decodedAssembly.append(f"    PUSH {val}")
    decodedAssembly.pop()
    decodedAssembly.append("    POP r0")

    return decodedAssembly

def letterSplit(string: str, char: str = " ") -> list[str]:
    quote1 = False
    quote2 = False
    
    splits = []
    word = ""
    for character in string:
        if character == "'":
            word += character
            quote1 = not quote1
            continue
        elif quote1:
            word += character
            continue
        if character == '"':
            word += character
            quote2 = not quote2
            continue
        elif quote2:
            word += character
            continue            
        if character == char:
            splits.append(word)
            word = ""
            continue
        word += character
    splits.append(word)

    return splits

def loadIncludes(instructions: list[str]) -> list[str]:
    new_instructions = []

    hasInclude = False
    for instruction in instructions:
        if instruction[:8] != ".include":
            new_instructions.append(instruction)
            continue
        if instruction[-5:] != ".bbpl":
            new_instructions.append(instruction)
            continue

        name = instruction[8:].strip()
        try:
            if name in nestedFiles:
                print(f"A file contains an nested include of {name}.")
                return ["FAIL"]
            
            with open(f"Bear-16_CPU/Software/BBPL/{name}", "r") as includedFile:
                for line in includedFile:
                    new_instructions.append(line.replace('\n', ''))
                nestedFiles.append(name)
        except FileNotFoundError:
            print(f"File {name} does not exist.")
            return ["FAIL"]
        hasInclude = True

    if hasInclude:
        new_instructions = loadIncludes(new_instructions)
        nestedFiles.pop()

    return new_instructions

def main():
    global nestedFiles
    nestedFiles = []

    print("Welcome to the BBPL Compiler")
    fileName = "ROM.bbpl"#getFile()
    nestedFiles.append(fileName)
    assembly = decode(fileName)
    if assembly[0] == "FAIL":
        print("An error occurred.")
        input("Press anything to continue...")
        return
    writeFile(fileName, assembly)

    print("Complete")

if __name__ == "__main__":
    main()