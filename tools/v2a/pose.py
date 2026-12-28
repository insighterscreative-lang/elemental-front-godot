import sys, json, cv2, mediapipe as mp
from mediapipe.tasks.python import vision, BaseOptions
src, out = sys.argv[1], sys.argv[2]
opt = vision.PoseLandmarkerOptions(base_options=BaseOptions(model_asset_path='/home/claude/v2a/pose_heavy.task'), running_mode=vision.RunningMode.VIDEO, num_poses=1, min_pose_detection_confidence=0.5, min_tracking_confidence=0.5)
cap = cv2.VideoCapture(src); fps = cap.get(cv2.CAP_PROP_FPS) or 30
W, H = int(cap.get(3)), int(cap.get(4))
fr = []
with vision.PoseLandmarker.create_from_options(opt) as lm:
    i = 0
    while True:
        ok, img = cap.read()
        if not ok: break
        im = mp.Image(image_format=mp.ImageFormat.SRGB, data=cv2.cvtColor(img, cv2.COLOR_BGR2RGB))
        r = lm.detect_for_video(im, int(i * 1000 / fps))
        if r.pose_world_landmarks:
            w = [[p.x, p.y, p.z, p.visibility] for p in r.pose_world_landmarks[0]]
            n = [[p.x, p.y] for p in r.pose_landmarks[0]]
            fr.append({'w': w, 'n': n})
        else:
            fr.append(None)
        i += 1
json.dump({'fps': fps, 'W': W, 'H': H, 'f': fr}, open(out, 'w'))
print('frames', len(fr), 'detectados', sum(1 for x in fr if x), 'fps', fps)
