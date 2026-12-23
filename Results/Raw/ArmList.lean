import Results.Raw.Arms0
import Results.Raw.Arms1
import Results.Raw.Arms2
import Results.Raw.Arms3
import Results.Raw.Arms4

/-!
# Results.Raw.ArmList

All trial arms of the locked run.
Written by scripts/records.py; do not edit.
-/

namespace Organum.Results
open Organum

/-- the 673 arms of the locked run. -/
def arms : List Arm :=
  ((([arm0, arm1, arm2, arm3, arm4, arm5, arm6, arm7, arm8, arm9, arm10, arm11, arm12, arm13, arm14, arm15, arm16, arm17, arm18, arm19, arm20, arm21, arm22, arm23, arm24, arm25, arm26, arm27, arm28, arm29, arm30, arm31, arm32, arm33, arm34, arm35, arm36, arm37, arm38, arm39, arm40, arm41, arm42, arm43, arm44, arm45, arm46, arm47, arm48, arm49, arm50, arm51, arm52, arm53, arm54, arm55, arm56, arm57, arm58, arm59] ++
  ([arm60, arm61, arm62, arm63, arm64, arm65, arm66, arm67, arm68, arm69, arm70, arm71, arm72, arm73, arm74, arm75, arm76, arm77, arm78, arm79, arm80, arm81, arm82, arm83, arm84, arm85, arm86, arm87, arm88, arm89, arm90, arm91, arm92, arm93, arm94, arm95, arm96, arm97, arm98, arm99, arm100, arm101, arm102, arm103, arm104, arm105, arm106, arm107, arm108, arm109, arm110, arm111, arm112, arm113, arm114, arm115, arm116, arm117, arm118, arm119] ++
  [arm120, arm121, arm122, arm123, arm124, arm125, arm126, arm127, arm128, arm129, arm130, arm131, arm132, arm133, arm134, arm135, arm136, arm137, arm138, arm139, arm140, arm141, arm142, arm143, arm144, arm145, arm146, arm147, arm148, arm149, arm150, arm151, arm152, arm153, arm154, arm155, arm156, arm157, arm158, arm159, arm160, arm161, arm162, arm163, arm164, arm165, arm166, arm167, arm168, arm169, arm170, arm171, arm172, arm173, arm174, arm175, arm176, arm177, arm178, arm179])) ++
  ([arm180, arm181, arm182, arm183, arm184, arm185, arm186, arm187, arm188, arm189, arm190, arm191, arm192, arm193, arm194, arm195, arm196, arm197, arm198, arm199, arm200, arm201, arm202, arm203, arm204, arm205, arm206, arm207, arm208, arm209, arm210, arm211, arm212, arm213, arm214, arm215, arm216, arm217, arm218, arm219, arm220, arm221, arm222, arm223, arm224, arm225, arm226, arm227, arm228, arm229, arm230, arm231, arm232, arm233, arm234, arm235, arm236, arm237, arm238, arm239] ++
  ([arm240, arm241, arm242, arm243, arm244, arm245, arm246, arm247, arm248, arm249, arm250, arm251, arm252, arm253, arm254, arm255, arm256, arm257, arm258, arm259, arm260, arm261, arm262, arm263, arm264, arm265, arm266, arm267, arm268, arm269, arm270, arm271, arm272, arm273, arm274, arm275, arm276, arm277, arm278, arm279, arm280, arm281, arm282, arm283, arm284, arm285, arm286, arm287, arm288, arm289, arm290, arm291, arm292, arm293, arm294, arm295, arm296, arm297, arm298, arm299] ++
  [arm300, arm301, arm302, arm303, arm304, arm305, arm306, arm307, arm308, arm309, arm310, arm311, arm312, arm313, arm314, arm315, arm316, arm317, arm318, arm319, arm320, arm321, arm322, arm323, arm324, arm325, arm326, arm327, arm328, arm329, arm330, arm331, arm332, arm333, arm334, arm335, arm336, arm337, arm338, arm339, arm340, arm341, arm342, arm343, arm344, arm345, arm346, arm347, arm348, arm349, arm350, arm351, arm352, arm353, arm354, arm355, arm356, arm357, arm358, arm359]))) ++
  (([arm360, arm361, arm362, arm363, arm364, arm365, arm366, arm367, arm368, arm369, arm370, arm371, arm372, arm373, arm374, arm375, arm376, arm377, arm378, arm379, arm380, arm381, arm382, arm383, arm384, arm385, arm386, arm387, arm388, arm389, arm390, arm391, arm392, arm393, arm394, arm395, arm396, arm397, arm398, arm399, arm400, arm401, arm402, arm403, arm404, arm405, arm406, arm407, arm408, arm409, arm410, arm411, arm412, arm413, arm414, arm415, arm416, arm417, arm418, arm419] ++
  ([arm420, arm421, arm422, arm423, arm424, arm425, arm426, arm427, arm428, arm429, arm430, arm431, arm432, arm433, arm434, arm435, arm436, arm437, arm438, arm439, arm440, arm441, arm442, arm443, arm444, arm445, arm446, arm447, arm448, arm449, arm450, arm451, arm452, arm453, arm454, arm455, arm456, arm457, arm458, arm459, arm460, arm461, arm462, arm463, arm464, arm465, arm466, arm467, arm468, arm469, arm470, arm471, arm472, arm473, arm474, arm475, arm476, arm477, arm478, arm479] ++
  [arm480, arm481, arm482, arm483, arm484, arm485, arm486, arm487, arm488, arm489, arm490, arm491, arm492, arm493, arm494, arm495, arm496, arm497, arm498, arm499, arm500, arm501, arm502, arm503, arm504, arm505, arm506, arm507, arm508, arm509, arm510, arm511, arm512, arm513, arm514, arm515, arm516, arm517, arm518, arm519, arm520, arm521, arm522, arm523, arm524, arm525, arm526, arm527, arm528, arm529, arm530, arm531, arm532, arm533, arm534, arm535, arm536, arm537, arm538, arm539])) ++
  ([arm540, arm541, arm542, arm543, arm544, arm545, arm546, arm547, arm548, arm549, arm550, arm551, arm552, arm553, arm554, arm555, arm556, arm557, arm558, arm559, arm560, arm561, arm562, arm563, arm564, arm565, arm566, arm567, arm568, arm569, arm570, arm571, arm572, arm573, arm574, arm575, arm576, arm577, arm578, arm579, arm580, arm581, arm582, arm583, arm584, arm585, arm586, arm587, arm588, arm589, arm590, arm591, arm592, arm593, arm594, arm595, arm596, arm597, arm598, arm599] ++
  ([arm600, arm601, arm602, arm603, arm604, arm605, arm606, arm607, arm608, arm609, arm610, arm611, arm612, arm613, arm614, arm615, arm616, arm617, arm618, arm619, arm620, arm621, arm622, arm623, arm624, arm625, arm626, arm627, arm628, arm629, arm630, arm631, arm632, arm633, arm634, arm635, arm636, arm637, arm638, arm639, arm640, arm641, arm642, arm643, arm644, arm645, arm646, arm647, arm648, arm649, arm650, arm651, arm652, arm653, arm654, arm655, arm656, arm657, arm658, arm659] ++
  [arm660, arm661, arm662, arm663, arm664, arm665, arm666, arm667, arm668, arm669, arm670, arm671, arm672]))))

end Organum.Results
