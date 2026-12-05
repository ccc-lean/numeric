import Lake
open Lake DSL

package nn

require tensor from "../tensor"

@[default_target]
lean_lib NNLean

lean_exe gpt where
  root := `Main

lean_exe mnist where
  root := `MnistMain
