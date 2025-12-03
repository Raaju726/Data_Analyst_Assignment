# =========================================
# 01_Time_Converter.py
# Converts minutes into hours:minutes format
# =========================================

def convert_minutes(minutes_list):
    """
    Converts a list of integers (minutes) into HH:MM format.
    Example:
        Input: [120, 135, 150, 165, 180]
        Output: ['02:00', '02:15', '02:30', '02:45', '03:00']
    """
    result = []
    for m in minutes_list:
        hours = m // 60
        mins = m % 60
        result.append(f"{hours:02d}:{mins:02d}")
    return result


# Example usage
if __name__ == "__main__":
    input_minutes = [120, 135, 150, 165, 180]
    output = convert_minutes(input_minutes)

    print("Input:", input_minutes)
    print("Output:", output)
