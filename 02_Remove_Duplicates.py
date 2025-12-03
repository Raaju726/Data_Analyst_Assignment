# =========================================
# 02_Remove_Duplicates.py
# Removes duplicate letters from each input string
# =========================================

def remove_duplicates(strings):
    """
    For each string, remove duplicate characters while preserving order.
    
    Example:
        Input: ["apple", "banana", "mississippi", "bookkeeper"]
        Output: ["aple", "ban", "misp", "bokepr"]
    """
    output_list = []

    for s in strings:
        seen = set()
        result = ""
        for ch in s:
            if ch not in seen:
                seen.add(ch)
                result += ch
        output_list.append(result)

    return output_list


# Example usage
if __name__ == "__main__":
    input_list = ["apple", "banana", "mississippi", "bookkeeper"]
    output = remove_duplicates(input_list)

    print("Input:", input_list)
    print("Output:", output)
